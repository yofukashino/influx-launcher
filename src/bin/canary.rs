#![windows_subsystem = "windows"]

use influx_launcher::{fluxer::FluxerBranch, InfluxBranch};

static INSTANCE_ID: &str = "influx-canary";
static FLUXER_BRANCH: FluxerBranch = FluxerBranch::Canary;
static DISPLAY_NAME: &str = "influx Canary";

#[tokio::main]
async fn main() {
    influx_launcher::launch(
        INSTANCE_ID,
        FLUXER_BRANCH,
        DISPLAY_NAME,
        InfluxBranch::Nightly,
    )
    .await;
}
