import sys
import tkinter as tk
from tkinter import messagebox

from .config import (
    ConfigError,
    ConfigMissing,
    apply_presets,
    create_default_config,
    load_config,
    preset_values,
)
from .ui import ask_create_config, run


def _show_error(exc: Exception) -> int:
    root = tk.Tk()
    root.withdraw()
    messagebox.showerror("Configuration error", str(exc))
    root.destroy()
    print(exc, file=sys.stderr)
    return 1


def main(
    client_id: str | None = None,
    region: str | None = None,
    base_url: str | None = None,
    timezone: str | None = None,
    station: str | None = None,
    username: str | None = None,
    password: str | None = None,
    show_exit_button: bool | None = None,
) -> int:
    """Start the app.

    All parameters are optional presets for the login parameters. A value that
    is not None and not an empty string is used instead of the stored one, but
    it is not written to the config file; only "Save" in a dialog does that.
    Exception: when there is no config file yet, the new file is created with
    the presets in place of the defaults.
    The password is only pre-filled on the sign-in screen, never stored.
    """
    try:
        presets = preset_values(
            client_id=client_id,
            region=region,
            base_url=base_url,
            timezone=timezone,
            station=station,
            username=username,
            show_exit_button=show_exit_button,
        )
        try:
            config = load_config()
        except ConfigMissing as missing:
            # First start on a new device: offer to create the file.
            if not ask_create_config(missing.path):
                print(missing, file=sys.stderr)
                return 1
            # The new file gets the defaults, with the presets in place.
            create_default_config(missing.path, presets)
            config = load_config(missing.path)
        else:
            config = apply_presets(config, presets)
    except ConfigError as exc:
        return _show_error(exc)
    run(config, password or "")
    return 0


if __name__ == "__main__":
    sys.exit(main())
