use std::path::PathBuf;

use electron_hook::FlatpakID;

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum FluxerBranch {
    Stable,
    Canary,
}


pub enum FluxerPath {
    Filesystem(PathBuf),
    FlatpakId(FlatpakID),
    String
}



#[cfg(windows)]
pub fn get_fluxer(branch: FluxerBranch) -> Option<FluxerPath> {
    use crate::windows::get_latest_executable;
    let local_appdata = dirs::data_local_dir()?;

    let name = match branch {
        FluxerBranch::Stable => "Fluxer",
        FluxerBranch::Canary => "FluxerCanary",
    };

    let dir = local_appdata.join(name);

    if !dir.join("Update.exe").exists() {
        return None;
    }

    let executable = get_latest_executable(&dir).ok()?;

    Some(FluxerPath::Filesystem(executable))
}

// In order:
// Try ~/.local/share/<fluxer>
// Try ~/.dvm/branches/<fluxer>
// Try /usr/bin/fluxer-<fluxer>
// Try checking if it's in PATH
// Try ~/.local/share/flatpak/app/<fluxer>
// Try /var/lib/flatpak/app/<fluxer>

#[cfg(target_os = "linux")]
pub fn get_fluxer(branch: FluxerBranch) -> Option<FluxerPath> {
    use std::process::Command;

    let local_share = dirs::data_local_dir()?;

    // Try non-flatpak installs first.
    let (name, lower_name) = match branch {
        FluxerBranch::Stable => ("Fluxer", "stable"),
        FluxerBranch::Canary => ("FluxerCanary", "canary"),
    };

    // On linux, the executable is at /home/user/.local/share/FluxerCanary/FluxerCanary
    let executable = local_share.join(name).join(name);

    if executable.is_file() {
        return Some(FluxerPath::Filesystem(executable));
    }

    // If that doesn't work, try $HOME/.dvm/branches
    let executable = dirs::home_dir()?.join(format!(".dvm/branches/{lower_name}/{name}/{name}"));
    if executable.is_file() {
        return Some(FluxerPath::Filesystem(executable));
    }

    let executable = PathBuf::from(format!("/usr/bin/fluxer-{lower_name}"));
    if executable.is_file() {
        return Some(FluxerPath::Filesystem(executable));
    }

    // As a last resort, try checking if it's in PATH
    let command = if branch == FluxerBranch::Stable {
        "fluxer".to_string()
    } else {
        format!("fluxer-{lower_name}")
    };

    let command_output = Command::new("sh")
        .arg("-c")
        .arg(format!("command -v {}", command))
        .output()
        .ok()?;

    if command_output.status.success() {
        let path = String::from_utf8(command_output.stdout).ok()?;
        let path = path.trim(); // Remove any trailing newline
        return Some(FluxerPath::Filesystem(PathBuf::from(path)));
    }

    let flatpak_name = match branch {
        FluxerBranch::Stable => "app.fluxer.Fluxer",
        FluxerBranch::Canary => "app.fluxer.FluxerCanary",
    };

    let flatpak_dir = local_share.join(format!("flatpak/app/{flatpak_name}/current/active/"));

    if flatpak_dir.is_dir() {
        return Some(FluxerPath::FlatpakId(FlatpakID::User(
            flatpak_name.to_string(),
        )));
    }

    let flatpak_dir = PathBuf::from(format!(
        "/var/lib/flatpak/app/{flatpak_name}/current/active/"
    ));

    if flatpak_dir.is_dir() {
        return Some(FluxerPath::FlatpakId(FlatpakID::System(
            flatpak_name.to_string(),
        )));
    }

    None
}

#[cfg(target_os = "macos")]
pub fn get_fluxer(name: &str) -> Option<PathBuf> {
    todo!();
}
