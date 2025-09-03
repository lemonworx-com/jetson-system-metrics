from jtop import jtop

import os
import time
import json
from datetime import datetime

import pytz

def get_env_var(var_name : str):
  env_var = os.getenv(var_name)
  if env_var == None:
    raise ValueError(f"{var_name} not set.")
  return env_var

WAIT_TIME_SECONDS = 60 * int(get_env_var("JTOP_LOG_INTERVAL_MINUTES"))

TZ_LOCALE = get_env_var("TIMEZONE")
local_tz = pytz.timezone(TZ_LOCALE)

# Log file path with timestamp
LOG_DIR = get_env_var("JTOP_LOG_DIR")
timestamp = datetime.now(local_tz).strftime("%Y-%m-%d-%H-%M-%S")
log_filename = f"jtop-{timestamp}.jsonl"
log_filepath =  os.path.join(LOG_DIR, log_filename)

print(f"[INFO] Logging all jtop stats to {log_filepath}")

with jtop() as jetson:
  if jetson.ok():
    with open(log_filepath, "w") as f:
      while jetson.ok():
        data = jetson.stats
        data["timestamp-ISO8601"] = datetime.now(local_tz).isoformat()
        # Serialise all values safely
        f.write(json.dumps(data, default=str) + "\n")
        f.flush()
        time.sleep(WAIT_TIME_SECONDS)
