#!/usr/bin/env bash
set -euo pipefail
sha256sum -c data/SHA256SUMS
Rscript --vanilla tests/test_agreement.R
Rscript --vanilla tests/test_scoring.R
Rscript --vanilla build.R
