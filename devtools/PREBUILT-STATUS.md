# FactLens prebuilt delivery

A push to work runs verification. With FACTLENS_PREBUILT_ENABLED=true and
FACTLENS_ARTIFACT_STORAGE_APPROVED=true, a public work push builds images on a
standard Ubuntu runner. FACTLENS_DEPLOY_ENABLED=true also enables the production
transaction. Keep approval off if the account can incur storage charges.
The original server build still requires 1.5 GiB available and 10 GiB free.
Do not switch to that path to bypass a failed import check.

Implemented and tested:

- Exact repository/workflow/run/attempt/event/work source verification. The three
  prerequisite job names must each occur once and be completed successfully. The
  current deployment job and overall run may still be in progress.
- Read-only authenticated API evidence collection, complete attempt-specific job
  pagination and latest work ref check. Token remains in memory; redirects fail.
- Docker archive inspection without extraction: bounded expansion, no path escape,
  links, device entries or duplicate paths; exactly three source-specific tags;
  expected config IDs, linux/amd64, revision labels, runtime command/user contracts,
  and API migration-control marker.
- Artifact API identity and ZIP validators reject wrong repository/work/SHA/run/
  attempt/name/ID, expired artifacts, mismatched outer digest, extra ZIP entries,
  links/encryption/oversized files, wrong inner manifest and archive checksum. These
  are wired before pinned SSH preparation in the deploy-prebuilt job.
- Import preflight validates checksum, archive and private environment ownership;
  observes available memory and both scratch/Docker disk free space. An exact-bundle
  measured policy with no OOM and reserve is mandatory. Disk floor remains 10 GiB,
  additionally reserving compressed/new/rollback image space.
- [Reviewed measurement](https://github.com/P-GISE/Fact-checking-website/actions/runs/49104921733)
  recorded 403,902,464 bytes peak with no OOM, using isolated Docker 29.1.3,
  containerd, the loader, decompressor and fresh archive copy in one cgroup.
  The benchmark sets a 384 MiB soft memory threshold with no swap, retains the
  3 GiB hard ceiling and records the actual peak. The CI kernel differs from S2.
  Each exact bundle must stay under 448 MiB peak. The production check requires
  that peak plus 384 MiB available, matching Docker engine and storage driver,
  and 10 GiB plus the compressed archive and twice its expanded size.
- Three offline smoke tests and OS/library checks run before publication. No
  production credentials enter images or the isolated benchmark. One compressed
  bundle of at most 250 MiB is retained for one day. The storage approval applies
  only to a public repository with overage blocked. Recheck billing settings
  before adding a payment method or changing repository visibility.
- After deployment confirm the deployed SHA, all three running image IDs, public
  and loopback health, and preserved database and Redis IDs and mounts. The
  transaction retains prior images and restores the previous release on failure.
  Any recovery marker requires manual reconciliation. The importer never prunes
  images, performs migrations, or stops other services.
