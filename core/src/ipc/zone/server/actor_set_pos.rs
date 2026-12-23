use binrw::binrw;

use crate::common::{Position, WarpType, read_quantized_rotation, write_quantized_rotation};

#[binrw]
#[derive(Debug, Clone, Default)]
pub struct ActorSetPos {
    /// The direction to which the player should be facing.
    #[br(map = read_quantized_rotation)]
    #[bw(map = write_quantized_rotation)]
    pub rotation: f32,
    /// What kind of warp this is.
    pub warp_type: WarpType,
    /// Some kind of flags.
    pub arg: u8,
    /// The layer set to load the zone with, one of the IDs in the zone's LVB. If zero, the client picks one based on the territory type. The client reloads the zone's layout if this is different from the current one.
    pub transition_territory_filter_key: u32,
    /// The position to warp the player to.
    #[brw(pad_after = 4)] // padding, not read by the client
    pub position: Position,
}
