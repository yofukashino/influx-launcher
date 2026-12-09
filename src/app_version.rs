//! Helpers for ordering Fluxer `app-<version>` installation folders.

/// Compare two Fluxer app directory names (e.g. `app-1.2.3`, `app-2.0.0`)
/// such that higher versions sort first.
///
/// Entries whose names cannot be parsed as `app-<version>` sort after all
/// valid ones, keeping the original order among themselves.
#[cfg(any(windows, test))]
pub(crate) fn compare_app_dirs(a: &str, b: &str) -> std::cmp::Ordering {
    fn parse_version(s: &str) -> Result<Vec<u32>, ()> {
        // Split into prefix and version parts
        let version_str = s.split_once('-').map(|x| x.1).ok_or(())?;
        // Parse each numeric component
        version_str
            .split('.')
            .map(|num| num.parse().map_err(|_| ()))
            .collect()
    }

    match (parse_version(a), parse_version(b)) {
        (Ok(a_ver), Ok(b_ver)) => b_ver.cmp(&a_ver), // Both valid: compare versions
        (Ok(_), Err(_)) => std::cmp::Ordering::Less, // Valid < Invalid
        (Err(_), Ok(_)) => std::cmp::Ordering::Greater, // Invalid > Valid
        (Err(_), Err(_)) => std::cmp::Ordering::Equal, // Invalid entries stay at the end
    }
}