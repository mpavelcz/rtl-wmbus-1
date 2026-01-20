RPI Docker setup (RTL-SDR + wmbusmeters)

1) Plug in RTL-SDR and make sure it is visible on the host.
2) Generate the meter config from .env:

   envsubst < docker/wmbusmeters-data/etc/wmbusmeters.d/vodomer.conf.template > docker/wmbusmeters-data/etc/wmbusmeters.d/vodomer.conf

3) From this repo root, start the container:

   docker compose up -d

4) Watch live output:

   docker compose logs -f wmbusmeters

Files:
- docker-compose.yml
- docker/wmbusmeters-data/etc/wmbusmeters.conf
- docker/wmbusmeters-data/etc/wmbusmeters.d/vodomer.conf
- docker/wmbusmeters-data/etc/wmbusmeters.d/vodomer.conf.template
- docker/rtl_433-data
- .env

Notes:
- Uses privileged mode and /dev/bus/usb for RTL-SDR access.
- Logs go to docker/wmbusmeters-data/logs/wmbusmeters.log
- Edit the meter config if your driver or key differs.
- rtl_433 writes JSON to docker/rtl_433-data/rtl_433.json
- One RTL-SDR cannot be used by two containers at the same time. Use a second dongle or stop one service.

Switching scripts:
- Start wmbusmeters (stops rtl_433 first):
  `./scripts/start_wmbusmeters.sh`
- Start rtl_433 (stops wmbusmeters first):
  `./scripts/start_rtl_433.sh`
- Single command switch:
  `./scripts/sdr_switch.sh wmbusmeters`
  `./scripts/sdr_switch.sh rtl_433`

Autostart 24/7 (systemd):
1) Copy service file and edit the path to your repo (default is /opt/rtl-wmbus):
   `sudo cp systemd/sdr-autostart.service /etc/systemd/system/sdr-autostart.service`
2) Edit WorkingDirectory/ExecStart if needed:
   `sudo nano /etc/systemd/system/sdr-autostart.service`
3) Enable and start:
   `sudo systemctl daemon-reload`
   `sudo systemctl enable --now sdr-autostart.service`

The autostart uses last selected service from `.sdr_active`.
You can override the default with env var `SDR_DEFAULT` in the unit file.

DVB kernel modules on RPi:
- If you want the DVB drivers installed on RPi OS: `sudo apt install -y raspberrypi-kernel raspberrypi-bootloader`
- To load the DVB driver: `sudo modprobe dvb_usb_rtl28xxu`
- For RTL-SDR SDR mode you must blacklist those DVB drivers on the host (otherwise rtl_sdr cannot claim the device).
  Create `/etc/modprobe.d/rtl-sdr-blacklist.conf` with:
  ```
  blacklist dvb_usb_rtl28xxu
  blacklist rtl2832
  blacklist rtl2832_sdr
  ```
  Then reboot or replug the dongle.
  Without reboot (unbind/rebind):
  ```
  ls /sys/bus/usb/devices | rg '^1-'
  echo -n '1-1' | sudo tee /sys/bus/usb/drivers/usb/unbind >/dev/null
  echo -n '1-1' | sudo tee /sys/bus/usb/drivers/usb/bind >/dev/null
  ```
  Replace `1-1` with your RTL-SDR bus id (from `lsusb` or `lsusb -t`).
