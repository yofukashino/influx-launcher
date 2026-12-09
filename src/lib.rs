use std::path::PathBuf;

// For compiling the modloader DLL:
pub use electron_hook::*;

pub mod app_version;
pub mod constants;
pub mod fluxer;

// Library for the binaries to use:
#[cfg(windows)]
pub mod windows;

#[cfg(windows)]
pub use windows::*;

use clap::Parser;
use fluxer::{FluxerBranch, FluxerPath};

#[derive(clap::Parser, Debug)]
struct Args {
    /// To use a local instance of the mod, pass the path to the mod entrypoint.
    ///
    /// e.g. `--local "~/.config/influx/dist/loader.js`
    #[clap(short, long)]
    pub local: Option<String>,

    /// To use a non generic fluxer path, for example app image.
    ///
    /// e.g. `--fluxer "~/fluxer.appimage"`
    #[clap(long, value_enum)]
    pub fluxer: Option<String>,

    /// Which branch of influx to launch.
    ///
    /// If you're running influx-stable, the default will be `stable`.
    ///
    /// If you're running  influx-canary, this will be `nightly`.
    #[clap(long, value_enum)]
    pub branch: Option<InfluxBranch>,

    /// Optional launch arguments to pass to the Fluxer executable
    ///
    /// e.g. `-- --start-minimized --enable-blink-features=MiddleClickAutoscroll`
    #[clap(allow_hyphen_values = true, last = true)]
    pub launch_args: Vec<String>,
   
}
#[derive(clap::ValueEnum, Debug, Clone)]
pub enum InfluxBranch {
    Stable,
    Nightly,
}

fn show_error(title: &str, message: &str) {
    #[cfg(not(windows))]
    {
        use dialog::DialogBox as _;
        let _ = dialog::Message::new(message.to_string())
            .title(title.to_string())
            .show();
    }

    #[cfg(windows)]
    messagebox(title, message, MessageBoxIcon::Error);
}

pub async fn launch(
    instance_id: &str,
    branch: FluxerBranch,
    display_name: &str,
    influx_branch: InfluxBranch,
) {
    let args = Args::parse();

    let influx_branch = match args.branch {
        Some(branch) => branch,
        None => influx_branch,
    };

    let Some(fluxer_dir) = args
    .fluxer
    .map(|path| FluxerPath::Filesystem(PathBuf::from(path)))
    .or_else(|| fluxer::get_fluxer(branch)) else {
        let title = format!("No {display_name} installation found!");
        let message = format!(
            "influx couldn't find your Fluxer installation.\n\
			Try reinstalling {display_name} and try again."
        );

        show_error(&title, &message);

        return;
    };

    let library_path = constants::get_library_path();

    let Some(assets_dir) = constants::asset_cache_dir() else {
        show_error(
            &format!("Failed to initialize {display_name}"),
            "influx couldn't determine your data directory.",
        );
        return;
    };

    // If `--local` is provided, use a local build. Otherwise, download assets.
    let mod_entrypoint = if let Some(local_path) = args.local {
        local_path
    } else {
        let entrypoint = assets_dir.join(constants::MOD_ENTRYPOINT);

        // We can usually attempt to run Fluxer even if the downloads fail, so
        // fall back to the previous installation when one exists.
        /*   if let Err(e) = updater::download_assets(influx_branch).await {
            eprintln!("[influx launcher] Failed to update influx: {e}");

            if !entrypoint.exists() {
                let title = format!("Failed to update {display_name}");
                let message = format!(
                    "influx couldn't download the latest version.\n\
                    You can try reinstalling {display_name} and try again.\n\n\
                    Error: {e}"
                );

                show_error(&title, &message);

                return;
            }

            println!("[influx launcher] Using previous installation.");
        } */

        entrypoint
            .to_string_lossy()
            .replace("\\", "\\\\")
            .to_string()
    };

    let asar = match electron_hook::asar::Asar::new()
        .with_id(instance_id)
        .with_mod_entrypoint(&mod_entrypoint)
        .with_template(include_str!("./require.js"))
        .with_wm_class(&format!("influx"))
        .create()
    {
        Ok(asar) => asar,
        Err(e) => {
            show_error(
                &format!("Failed to launch {display_name}"),
                &format!("influx couldn't create its launcher files.\n\nError: {e}"),
            );
            return;
        }
    };

    let asar_path = asar.to_string_lossy().to_string();

    match fluxer_dir {
        FluxerPath::Filesystem(fluxer_dir) => {
            let fluxer_dir = fluxer_dir.to_string_lossy().to_string();

            if let Err(e) = electron_hook::launch(
                &fluxer_dir,
                &library_path,
                &asar_path,
                args.launch_args,
                false,
            ) {
                show_error(
                    &format!("Failed to launch {display_name}"),
                    &format!("influx couldn't start Fluxer.\n\nError: {e}"),
                );
            }
        }
        #[cfg(target_os = "linux")]
        FluxerPath::FlatpakId(id) => {
            if let Err(e) = electron_hook::launch_flatpak(
                &id,
                &library_path,
                &asar_path,
                args.launch_args,
                false,
            ) {
                show_error(
                    &format!("Failed to launch {display_name}"),
                    &format!("influx couldn't start Fluxer.\n\nError: {e}"),
                );
            }
        }
        #[cfg(not(target_os = "linux"))]
        FluxerPath::FlatpakId(_) => {
            panic!("Flatpak is only supported on Linux");
        }
        FluxerPath::String => todo!(),
    }
}
