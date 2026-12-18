use std::{cmp::Ordering, fs::read_dir, os::unix::fs::MetadataExt, path::PathBuf};

use kawari::config::Config;
use physis::Version;
use tokio::task::JoinSet;

use crate::sha1::Sha1;

pub mod sha1;

pub async fn list_patch_files(
    subdirectory: &str,
    game_version: &Version<'_>,
    config: &Config,
) -> Vec<(String, u64, String)> {
    let dir_path: PathBuf = [config.patch.patches_location.as_str(), subdirectory]
        .iter()
        .collect();
    // If the dir doesn't exist, pretend there is no patch files
    let Ok(dir) = read_dir(&dir_path) else {
        return Vec::new();
    };
    let mut entries: Vec<_> = dir.flatten().collect();
    entries.sort_by_key(|dir| dir.path());
    let mut game_patches: Vec<_> = entries
        .into_iter()
        .flat_map(|entry| {
            let Ok(meta) = entry.metadata() else {
                return vec![];
            };
            if meta.is_dir() {
                return vec![];
            }
            if meta.is_file() && entry.file_name().to_str().unwrap().contains(".patch") {
                return vec![entry.path()];
            }
            vec![]
        })
        .collect();
    game_patches.sort_by(|a, b| {
        // Ignore H/D in front of filenames
        let a_path = a
            .as_path()
            .file_name()
            .unwrap()
            .to_str()
            .unwrap()
            .to_string();
        if a_path.starts_with("H") {
            return Ordering::Less;
        }
        let b_path = b
            .as_path()
            .file_name()
            .unwrap()
            .to_str()
            .unwrap()
            .to_string();
        /*if b_path.starts_with("H") {
            return Ordering::Greater;
        }*/
        a_path.partial_cmp(&b_path).unwrap()
    }); // ensure we're actually installing them in the correct order
    let patches: Vec<String> = game_patches
        .iter()
        .map(|x| x.file_stem().unwrap().to_str().unwrap().to_string())
        .collect();

    let mut set = JoinSet::new();
    for patch in patches {
        let patch_str: String = patch.clone();
        if game_version.0.partial_cmp(patch_str.as_str()).unwrap() == Ordering::Less {
            let filename: PathBuf = [dir_path.to_str().unwrap(), &*format!("{patch_str}.patch")]
                .iter()
                .collect();
            set.spawn(async move {
                let file = std::fs::File::open(&*filename).unwrap();
                let metadata = file.metadata().unwrap();

                let sha1 = Sha1::from(std::fs::read(&filename).unwrap())
                    .digest()
                    .to_string();

                (patch_str, metadata.size(), sha1)
            });
        }
    }

    set.join_all().await
}
