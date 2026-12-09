const { app } = require('electron');
const path = require('path');
const fs = require("fs")

const originalAsarPath =   path.resolve(__dirname, process.env.MODLOADER_ORIGINAL_ASAR_RELATIVE);
const pkg = JSON.parse(
        fs.readFileSync(path.join(
        originalAsarPath,
        "package.json"
    ), "utf8")
    );

// This redirects the relaunch function to launch the modloader executable instead of the original executable
// There is a bug on Linux where Fluxer does not relaunch. This is an electron bug, and I haven't figured out how to fix it yet.
// See: https://github.com/electron/electron/issues/41463
if (process.env.MODLOADER_EXECUTABLE) {
  const _relaunch = app.relaunch;

  app.relaunch = (options = {}) => {
    let args = process.argv.slice(1);
    try {
      args = JSON.parse(process.env.MODLOADER_PROCESS_ARGV);
    } catch (e) {
      console.error('Failed to parse MODLOADER_PROCESS_ARGV', e);
    }

    _relaunch.call(app, {
      args,
      execPath: process.env.MODLOADER_EXECUTABLE,
    });
  };
}

// Electron sets the UA to include the app name, which in this case is "influx".
// So we need to overwrite the UA to say "fluxer" instead.

const { session } = require('electron');

app.on('ready', () => {
  const ua = session.defaultSession.getUserAgent();
  const cleanUA = ua.replace('influx', 'fluxer').replace('Influx', 'Fluxer');
  session.defaultSession.setUserAgent(cleanUA);
});

// fluxer will try to set the name to `fluxer-{branch}` so we intercept that and change it to `influx-{branch}` so that the wm_class is correct

const _setName = app.setName;

app.setName = (name) => {
  name = name.replace('fluxer', 'influx').replace('Fluxer', 'Influx');
  _setName.call(app, name);
};

const _setDesktopName = app.setDesktopName;

app.setDesktopName = (name) => {
  name = name.replace('fluxer', 'influx').replace('Fluxer', 'Influx');
  _setDesktopName.call(app, name);
};

const _getAppPath = app.getAppPath;
app.getAppPath = () => {
  return originalAsarPath;
};

app.getVersion = () => pkg.version;

require(process.env.MODLOADER_MOD_ENTRYPOINT).inject(
  originalAsarPath,
  pkg
);
