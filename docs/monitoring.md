# Monitoring Documentation

## Monitoring Script

The project uses `scripts/monitor.sh` to monitor system resources and application health.

### Monitored Resources

- Disk usage
- Memory usage
- CPU usage
- Application health through the `/health` endpoint

### Execution

Run the monitoring script:

```bash
./scripts/monitor.sh
```

### Log File

Monitoring results are stored in `logs/monitor.log`.

The log records timestamps, resource usage and application health status. Warning messages are generated when configured resource thresholds are exceeded.

### Troubleshooting

Check recent monitoring results:

```bash
tail -n 20 logs/monitor.log
```
