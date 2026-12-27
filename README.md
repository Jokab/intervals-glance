# Intervals glance

Connect IQ widget for Forerunner 255S Music (`fr255sm`): fitness, fatigue and form from intervals.icu as a glance and three detail pages.

## API key

Copy `source/Secrets.mc.example` to `source/Secrets.mc` (git-ignored) and put the intervals.icu API key in it.

## Build

```sh
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
monkeyc -d fr255sm -f monkey.jungle -o bin/intervals.prg -y developer_key.der
connectiq && monkeydo bin/intervals.prg fr255sm
```

The `fr255sm` device files come from the Connect IQ SDK Manager, which needs a Garmin login.
