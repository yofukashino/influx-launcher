#![windows_subsystem = "windows"]

use influx_launcher::{fluxer::FluxerBranch, InfluxBranch};

static INSTANCE_ID: &str = "influx-stable";
static FLUXER_BRANCH: FluxerBranch = FluxerBranch::Stable;
static DISPLAY_NAME: &str = "influx Stable";

#[tokio::main]
async fn main() {
    influx_launcher::launch(
        INSTANCE_ID,
        FLUXER_BRANCH,
        DISPLAY_NAME,
        InfluxBranch::Stable,
    )
    .await;
}
