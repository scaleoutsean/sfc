# Observed SFC InfluxDB schema

Observed database `sfc`, schema `iox`, on InfluxDB 3 Core 3.12.3.
The original measurements were queried on **2026-12-11 (UTC)**;
`qos_policies` was verified on **2026-12-12 (UTC)**.

This records the schema observed in the running database on those dates, not a
complete inventory of everything SFC can collect. Tables and optional fields only
appear after corresponding data has been written. Absence here does not mean
that a collector or feature is unsupported. System tables are excluded.
No metric values, credentials, or cluster identifiers are included.

In version v2.4.1, `schedules` appear as well while QoS histogram tables (if enabled) 
contain additional fields. See the queries at the bottom to check your current schema.

## Summary

| Measurement | Columns | Tags | Numeric fields | String fields |
| --- | ---: | ---: | ---: | ---: |
| [accounts](#accounts) | 6 | 3 | 2 | 0 |
| [cluster_capacity](#cluster_capacity) | 28 | 1 | 26 | 0 |
| [cluster_faults](#cluster_faults) | 7 | 2 | 4 | 0 |
| [cluster_performance](#cluster_performance) | 14 | 1 | 12 | 0 |
| [node_performance](#node_performance) | 6 | 2 | 3 | 0 |
| [qos_policies](#qos_policies) | 7 | 2 | 4 | 0 |
| [volume_performance](#volume_performance) | 24 | 3 | 20 | 0 |
| [volumes](#volumes) | 22 | 8 | 5 | 8 |
| **Total** | **114** | **22** | **76** | **8** |

Each measurement also has one `time` column, included in its column count.

## Reading the schema

- **Tag** and **Field** classifications come from `system.influxdb_schema`;
  SQL types and nullability come from `information_schema.columns`.
- `Int64` is a signed integer, `Float64` a floating-point number, and
  `Utf8` a string. Tags are exposed as `Dictionary(Int32, Utf8)`, meaning
  dictionary-encoded strings, not integer identifiers.
- Every observed column except `time` is nullable. `time` is non-nullable
  and has nanosecond timestamp precision: `Timestamp(ns)`.
- Names and capitalization are preserved exactly, including
  `compressioN_factor` and `bestPractices`. Double-quote column names in SQL
  to preserve case, for example `"compressioN_factor"`.
- `cluster_capacity.name` and `cluster_performance.name` identify the
  cluster; the other observed measurements use a `cluster` tag.
- `cluster_faults.total` is currently a **tag**, not a numeric field.
  Likewise, `volumes.enable_512e` is a string tag, not a Boolean field.
  These are observations, not corrections to the stored schema.

## accounts

| Column | Kind | SQL type |
| --- | --- | --- |
| `active` | Field | `Int64` |
| `cluster` | Tag | `Dictionary(Int32, Utf8)` |
| `id` | Tag | `Dictionary(Int32, Utf8)` |
| `name` | Tag | `Dictionary(Int32, Utf8)` |
| `time` | Timestamp | `Timestamp(ns)` |
| `volume_count` | Field | `Int64` |

## cluster_capacity

| Column | Kind | SQL type |
| --- | --- | --- |
| `active_block_space` | Field | `Int64` |
| `active_sessions` | Field | `Int64` |
| `average_iops` | Field | `Int64` |
| `cluster_recent_io_size` | Field | `Int64` |
| `compressioN_factor` | Field | `Float64` |
| `current_iops` | Field | `Int64` |
| `dedupe_factor` | Field | `Float64` |
| `max_iops` | Field | `Int64` |
| `max_overprovisionable_space` | Field | `Int64` |
| `max_provisioned_space` | Field | `Int64` |
| `max_used_metadata_space` | Field | `Int64` |
| `max_used_space` | Field | `Int64` |
| `name` | Tag | `Dictionary(Int32, Utf8)` |
| `non_zero_blocks` | Field | `Int64` |
| `peak_active_sessions` | Field | `Int64` |
| `peak_iops` | Field | `Int64` |
| `provisioned_space` | Field | `Int64` |
| `snapshot_non_zero_blocks` | Field | `Int64` |
| `storage_efficiency` | Field | `Float64` |
| `thin_factor` | Field | `Float64` |
| `time` | Timestamp | `Timestamp(ns)` |
| `total_ops` | Field | `Int64` |
| `unique_block_space` | Field | `Int64` |
| `unique_blocks` | Field | `Int64` |
| `used_block_space` | Field | `Int64` |
| `used_metadata_space_in_snapshots` | Field | `Int64` |
| `used_space` | Field | `Int64` |
| `zero_blocks` | Field | `Int64` |

## cluster_faults

| Column | Kind | SQL type |
| --- | --- | --- |
| `bestPractices` | Field | `Int64` |
| `cluster` | Tag | `Dictionary(Int32, Utf8)` |
| `critical` | Field | `Int64` |
| `error` | Field | `Int64` |
| `time` | Timestamp | `Timestamp(ns)` |
| `total` | Tag | `Dictionary(Int32, Utf8)` |
| `warning` | Field | `Int64` |

## cluster_performance

| Column | Kind | SQL type |
| --- | --- | --- |
| `actual_iops` | Field | `Int64` |
| `average_iops` | Field | `Int64` |
| `client_queue_depth` | Field | `Int64` |
| `cluster_utilization` | Field | `Float64` |
| `latency_usec` | Field | `Int64` |
| `name` | Tag | `Dictionary(Int32, Utf8)` |
| `normalized_iops` | Field | `Int64` |
| `read_bytes_last_sample` | Field | `Int64` |
| `read_latency_usec` | Field | `Int64` |
| `read_ops_last_sample` | Field | `Int64` |
| `time` | Timestamp | `Timestamp(ns)` |
| `write_bytes_last_sample` | Field | `Int64` |
| `write_latency_usec` | Field | `Int64` |
| `write_ops_last_sample` | Field | `Int64` |

## node_performance

| Column | Kind | SQL type |
| --- | --- | --- |
| `cluster` | Tag | `Dictionary(Int32, Utf8)` |
| `cpu` | Field | `Int64` |
| `id` | Tag | `Dictionary(Int32, Utf8)` |
| `network_utilization_cluster` | Field | `Int64` |
| `network_utilization_storage` | Field | `Int64` |
| `time` | Timestamp | `Timestamp(ns)` |

## volume_performance

| Column | Kind | SQL type |
| --- | --- | --- |
| `actual_iops` | Field | `Int64` |
| `async_delay` | Field | `Int64` |
| `average_io_size` | Field | `Int64` |
| `burst_io_credit` | Field | `Int64` |
| `client_queue_depth` | Field | `Int64` |
| `cluster` | Tag | `Dictionary(Int32, Utf8)` |
| `id` | Tag | `Dictionary(Int32, Utf8)` |
| `latency_usec` | Field | `Int64` |
| `name` | Tag | `Dictionary(Int32, Utf8)` |
| `non_zero_blocks` | Field | `Int64` |
| `normalized_iops` | Field | `Int64` |
| `read_bytes` | Field | `Int64` |
| `read_bytes_last_sample` | Field | `Int64` |
| `read_latency_usec` | Field | `Int64` |
| `read_ops_last_sample` | Field | `Int64` |
| `throttle` | Field | `Float64` |
| `time` | Timestamp | `Timestamp(ns)` |
| `volume_size` | Field | `Int64` |
| `volume_utilization` | Field | `Float64` |
| `write_bytes` | Field | `Int64` |
| `write_bytes_last_sample` | Field | `Int64` |
| `write_latency_usec` | Field | `Int64` |
| `write_ops_last_sample` | Field | `Int64` |
| `zero_blocks` | Field | `Int64` |

## volumes

| Column | Kind | SQL type |
| --- | --- | --- |
| `access` | Tag | `Dictionary(Int32, Utf8)` |
| `account_id` | Tag | `Dictionary(Int32, Utf8)` |
| `block_size` | Field | `Int64` |
| `cluster` | Tag | `Dictionary(Int32, Utf8)` |
| `enable_512e` | Tag | `Dictionary(Int32, Utf8)` |
| `fifo_size` | Field | `Int64` |
| `id` | Tag | `Dictionary(Int32, Utf8)` |
| `min_fifo_size` | Field | `Int64` |
| `name` | Tag | `Dictionary(Int32, Utf8)` |
| `qos_policy_id` | Field | `Int64` |
| `scsi_naa_dev_id` | Tag | `Dictionary(Int32, Utf8)` |
| `time` | Timestamp | `Timestamp(ns)` |
| `total_size` | Field | `Int64` |
| `va_docker_name` | Field | `Utf8` |
| `va_fstype` | Field | `Utf8` |
| `va_provisioning` | Field | `Utf8` |
| `va_trident_backend_uuid` | Field | `Utf8` |
| `va_trident_platform` | Field | `Utf8` |
| `va_trident_platform_version` | Field | `Utf8` |
| `va_trident_plugin` | Field | `Utf8` |
| `va_trident_version` | Field | `Utf8` |
| `vol_cg_group_id` | Tag | `Dictionary(Int32, Utf8)` |

## qos_policies

The low-frequency `ListQoSPolicies` collector writes one point per policy
(hourly by default). The schema was verified in InfluxDB on 2026-12-12;
the policy table was also confirmed to display data in Grafana.

| Column | Kind | SQL type |
| --- | --- | --- |
| `cluster` | Tag | `Dictionary(Int32, Utf8)` |
| `qos_policy_id` | Field | `Int64` |
| `qos_policy_name` | Tag | `Dictionary(Int32, Utf8)` |
| `qos_policy_qos_burst_iops` | Field | `Int64` |
| `qos_policy_qos_max_iops` | Field | `Int64` |
| `qos_policy_qos_min_iops` | Field | `Int64` |
| `time` | Timestamp | `Timestamp(ns)` |

Volume membership is recorded separately as `volumes.qos_policy_id` for active
volumes; `0` means no policy. Snapshots can miss changes between collections,
and deleted or reused policy IDs or names can make historical attribution
ambiguous. No policy points are written for an empty list. See the
[QoS policy documentation](docs/dashboards.md#qos-policies-qos_policies) for
timestamp and historical correlation caveats.

## Query the current schema

Run these read-only commands from the repository root to inspect changes
after enabling additional collectors or configuring more SolidFire features:

```sh
docker compose exec -T utils influxdb3 query --database sfc "SHOW TABLES" --format json |
  jq -r '.[] | select(.table_schema == "iox") | .table_name'

docker compose exec utils influxdb3 query --database sfc \
  'SELECT * FROM system.influxdb_schema ORDER BY measurement, key'

docker compose exec utils influxdb3 query --database sfc \
  "SELECT table_name, column_name, data_type, is_nullable
   FROM information_schema.columns
   WHERE table_schema = 'iox'
   ORDER BY table_name, ordinal_position"
```

Add `--format json` after `--database sfc` for machine-readable output.
See [dashboard documentation](docs/dashboards.md) for query examples and the
[SQL dashboard](docs/dashboard-sql.json) for panels using the observed schema.
