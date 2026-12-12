# Linux (PipeWire) to Termux Audio Routing Manual

## 1. Termux Setup (Android Receiver)
```bash
pkg install pulseaudio
mkdir -p ~/.config/pulse
cp $PREFIX/etc/pulse/daemon.conf ~/.config/pulse/daemon.conf
cat << 'EOF' >> ~/.config/pulse/daemon.conf
default-sample-rate = 48000
default-fragments = 8
default-fragment-size-msec = 60
enable-remixing = no
EOF
```

```bash
pkill -9 pulseaudio
pulseaudio --start --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1;192.168.0.0/16 auth-anonymous=1" --exit-idle-time=-1
```

Pull down the Android notification shade and tap **Acquire wakelock** on the Termux notification. Set Termux battery usage to **Unrestricted** in Android Settings.

---

## 2. Linux Setup (PipeWire Sender)
```bash
mkdir -p ~/.config/pipewire/pipewire.conf.d
cat << 'EOF' > ~/.config/pipewire/pipewire.conf.d/termux-sink.conf
context.modules = [
    {
        name = libpipewire-module-pulse-tunnel
        args = {
            tunnel.mode = sink
            pulse.server.address = "tcp:192.168.73.237:4713"
            target.object = "OpenSL_ES_sink"
            pulse.latency = 500
            reconnect.interval.ms = 5000
            stream.props = {
                node.name = "termux_phone"
                node.description = "Termux Phone"
            }
        }
    }
]
EOF
```

```bash
pkill -9 -f "pipewire|wireplumber"
rm -f /run/user/1000/pulse/native /run/user/1000/pulse/pid
pipewire &
sleep 1
pipewire-pulse &
wireplumber &
```

```bash
sudo iw dev wlan0 set power_save off
```

---

## 3. Daily Usage Commands
```bash
pulseaudio --start --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1;192.168.0.0/16 auth-anonymous=1" --exit-idle-time=-1
```

```bash
pactl set-default-sink termux_phone
```

```bash
pactl set-default-sink alsa_output.pci-0000_00_1f.3.analog-stereo
```

```bash
adb forward tcp:4713 tcp:4713
```
