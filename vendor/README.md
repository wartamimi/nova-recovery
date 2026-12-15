# vendor/

Proprietary files (QTI keymaster, gatekeeper, qseecomd, touch firmware) are **never committed**. `device/xiaomi/citrus/extract-blobs.sh` copies them from a vendor folder of the owner's own POCO M3 firmware into `device/xiaomi/citrus/blobs/recovery/root/`, which is git-ignored. The list is `device/xiaomi/citrus/proprietary-files.txt`.

Builds without blobs (including the GitHub Actions build) boot, but cannot decrypt `/data`.
