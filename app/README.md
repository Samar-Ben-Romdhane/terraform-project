# Demo application

A tiny web application written with the Python standard library only (no package to install), so
the instances can start it without reaching any package repository.

| Route | Answer |
|---|---|
| `/` | HTML page: host name, instance ID, Availability Zone, uptime, requests served by *this* instance, version. The header colour is derived from the instance ID, so each server looks different. |
| `/health` | `ok` |
| `/api/info` | the same data as JSON |

The load balancer health check uses `/`. Health check requests (user agent `ELB-HealthChecker`) are
not counted in `requests_served`.

## Run it locally

```bash
APP_PORT=8080 APP_NAME=local APP_VERSION=dev python3 app/server.py
curl http://localhost:8080/api/info
```

## How it is deployed

The `compute` module embeds `app/server.py` in the Launch Template user data and starts it as a
systemd service (`demoapp`) running as an unprivileged user. Changing this file, or the
`app_version` variable, creates a new Launch Template version that every newly launched instance
uses. To roll it out, terminate the running instances one at a time and let the Auto Scaling Group
replace them (the Learner Lab does not allow the automatic instance refresh).
