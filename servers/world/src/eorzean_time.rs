//! Helpers for Eorzean time.

/// How many Eorzean seconds are in an Eorzean day.
const EORZEAN_DAY: i64 = 24 * 60 * 60;

/// Parses a time of day such as "18:30" into Eorzean seconds.
pub fn parse_time_of_day(time: &str) -> Option<i64> {
    let (hours, minutes) = time.trim().split_once(':')?;
    let hours: u8 = hours.parse().ok()?;
    let minutes: u8 = minutes.parse().ok()?;

    (hours < 24 && minutes < 60).then_some((hours as i64 * 60 + minutes as i64) * 60)
}

/// Returns the offset (in Eorzean seconds) that moves the client's clock forward to `time_of_day`.
pub fn offset_to_time_of_day(time_of_day: i64, unix_milliseconds: u64) -> i64 {
    // An Eorzean day is 70 minutes long, so time passes 144/7 times faster.
    let eorzean_seconds = (unix_milliseconds * 144 / 7 / 1000) as i64;

    (time_of_day - eorzean_seconds).rem_euclid(EORZEAN_DAY)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_parse_time_of_day() {
        assert_eq!(parse_time_of_day("0:00"), Some(0));
        assert_eq!(parse_time_of_day("06:30"), Some(23400));
        assert_eq!(parse_time_of_day("23:59"), Some(86340));
        assert_eq!(parse_time_of_day("24:00"), None);
        assert_eq!(parse_time_of_day("12:60"), None);
        assert_eq!(parse_time_of_day("-1:00"), None);
        assert_eq!(parse_time_of_day("1200"), None);
    }

    #[test]
    fn test_offset_to_time_of_day() {
        // It's 1:00 after 175 real seconds.
        assert_eq!(offset_to_time_of_day(3600, 175_000), 0);
        assert_eq!(offset_to_time_of_day(7200, 175_000), 3600);
        // Going back to an earlier time goes to the next day instead.
        assert_eq!(offset_to_time_of_day(0, 175_000), 23 * 3600);
    }
}
