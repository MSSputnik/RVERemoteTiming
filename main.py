"""Start the app from a script, for environments that cannot run a module.

Example: Pydroid 3 on Android, where a file is opened in the editor and run.
Elsewhere use `uv run python -m rve_timing`.
"""

import os
import sys

# Import it here otherwise it is run as console command in pydroid 3
import tkinter  # noqa: F401

# The config file is looked up relative to the working directory. Pydroid may
# run the script from another folder, so start in the folder of this file.
os.chdir(os.path.dirname(os.path.abspath(__file__)))

from rve_timing.__main__ import main

# Optional presets for the login parameters. Copy and paste is unreliable in
# Pydroid 3, so set the values here instead. None or "" keeps the stored value.
# A preset is used for this run only; it is not written to the config file
# unless it is saved in the "Set Login Parameters ..." / "Settings ..." dialog.
# If no config file exists yet, the new file is created with these values
# instead of the defaults.
# The password is only pre-filled on the sign-in screen and never stored.
CLIENT_ID = None # Set e.g.: "123dsafkkew"
REGION = None  # Default: "eu-west-1"
BASE_URL = None  # Default: "https://langstrecke-api.mssputnik.click"
TIMEZONE = None  # Default: "Europe/Berlin"
STATION = None  # "start", "3000m", "6000m" or "regattaleitung"
USERNAME = None # Set e.g.: "start"
PASSWORD = None # Set e.g.: "private password"
SHOW_EXIT_BUTTON = None  # True or False

# Paste configuration after this line

# Paste configuration before this line

sys.exit(
    main(
        client_id=CLIENT_ID,
        region=REGION,
        base_url=BASE_URL,
        timezone=TIMEZONE,
        station=STATION,
        username=USERNAME,
        password=PASSWORD,
        show_exit_button=SHOW_EXIT_BUTTON,
    )
)
