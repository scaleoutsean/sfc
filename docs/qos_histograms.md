# SolidFire QoS histograms

`ListVolumeQoSHistograms` returns running bucket counts per volume. A bucket
name describes what was measured. The value is how many times that bucket was
hit, not a percentage or a duration. Use the change between reads to see what
happened during a time range.

`SolidFire bucket counters → SFC stores each snapshot → Grafana plots differences between snapshots`

## What each histogram counts

| SolidFire JSON key | SFC measurement | What a bucket delta means |
| --- | --- | --- |
| `belowMinIopsPercentages` | `histogram_below_min_iops_percentages` | Samples below Min IOPS, classified by the fraction of Min IOPS **reached**, not the shortfall. |
| `minToMaxIopsPercentages` | `histogram_min_to_max_iops_percentages` | Samples classified by position in the Min-to-Max IOPS range. The 500 IOPS run supports `(IOPS − MinIOPS) / (MaxIOPS − MinIOPS)` for the buckets tested. Exact boundaries and burst behavior were not tested. |
| `targetUtilizationPercentages` | `histogram_target_utilization_percentage` | Samples classified by utilization. In the tested runs without throttling, the buckets matched `IOPS / MaxIOPS`. The effective target under throttling was not tested. |
| `throttlePercentages` | `histogram_throttle_percentages` | Samples classified by throttle percentage. Only `Bucket0` advanced in these tests. |
| `readBlockSizes` | `histogram_read_block_sizes` | Reads classified by request size in bytes. The controlled workload tested writes, not reads. |
| `writeBlockSizes` | `histogram_write_block_sizes` | Writes classified by request size in bytes. The tested 4 KiB writes landed in `Bucket4096To8191`. |

The [API example](https://docs.netapp.com/us-en/element-software/api/reference_element_api_listvolumeqoshistograms.html)
shows `result.qosHistograms[]`. Each entry has a `volumeID`, a `timestamp`, and
a `histograms` object keyed by the names above. The timestamp labels the API
response's histogram snapshot. It is not a timestamp for each observation.

## What we measured

On December 28, 2026, we polled volume ID 1 directly on a SolidFire Demo VM.
Its Min IOPS was 100 and its Max IOPS was 2,200. The workload used direct
4 KiB writes. We compared successive `ListVolumeQoSHistograms` responses with
`ListVolumeStats`. SFC was not in the measurement path.

| Workload | Interval | What changed |
| --- | ---: | --- |
| Idle | 10.09 s | `Bucket0` increased by 20 in both utilization and throttle. All other buckets were unchanged. |
| 500 IOPS | 41.21 s | 80 of 83 utilization samples landed in 20–39%. 72 of 83 Min-to-Max samples landed in 1–19%. The 4–8 KiB write bucket advanced by 20,780. |
| 50 IOPS | 30.73 s | All 62 below-min samples landed in 40–59%. The Min-to-Max buckets were unchanged. The 4–8 KiB write bucket advanced by 1,557. |
| 75 IOPS | 20.46 s | SolidFire reported 74–76 IOPS. All 41 below-min samples landed in 60–79%, not the 20–39% bucket that a shortfall would predict. |

The percentage counters advanced about twice per second, including while
idle. At 50 IOPS, `ListVolumeStats` also reported 25 writes per last sample.
This is consistent with a 500 ms sampling interval. It does not establish
that both APIs use the same internal sampler or that the cadence is identical
on other releases. The raw counts advanced between polls five seconds apart,
so the tests did not need a ten-minute wait.

Reported actual and normalized IOPS agreed in the 4 KiB runs. These tests
do not distinguish which rate the QoS buckets use for larger requests.

## From counts to dashboard values

- **Estimated seconds in a percentage bucket:** subtract consecutive values
  of the corresponding `_estimated_seconds` field (for example,
  `b_60_to_79_estimated_seconds` on `histogram_below_min_iops_percentages`).
  SFC writes a cumulative float next to each raw integer bucket in the four
  percentage histograms. At the default cadence, 41 new samples increase
  the field by 20.5 seconds. Older snapshots have only the raw fields;
  for those, multiply the count delta by the assumed sample duration.
- **Share of samples:** divide the bucket delta by the total sample delta for
  the same snapshots. Do not divide by two. Summing only the below-min buckets
  gives the distribution *among below-min samples*, not the share of all time.
  A full histogram such as throttle supplies an observed total that includes idle.
- **I/O by block size:** the delta is an operation count. Do not divide by two.
  These histograms have no `_estimated_seconds` fields. For a rate, divide by
  elapsed seconds between snapshots.

SFC assumes 0.5 seconds per sample, based on the observation above. If you
measure a different cadence on your cluster, set
`--qos-histogram-sample-seconds SECONDS` alongside `--experimental`. This
does not change the 600-second collection interval or rewrite existing data.
Do not subtract estimates across a change in the configured cadence: both
snapshots must use the same conversion factor.

Keep each volume's counter history separate. Treat a negative delta as a
discontinuity, not negative activity. We did not establish what resets the
counters. A reset can also go undetected if the counter has already grown past
its previous value at the next poll. A delta spans the entire gap between
snapshots, so it cannot tell you when within that gap each sample occurred.

See [the dashboard queries](dashboards.md#qos-histograms-histogram_) for SQL
and InfluxQL examples.
