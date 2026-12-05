#!/bin/bash
# Deploy cloudscale-site-analytics to ALL sites that run this plugin.
#
# Sites:
#   1. pi_wordpress  — andrewbaker.ninja
#   2. cs_wordpress  — help.cloudscale.consulting
#
# Usage: bash deploy-all-sites.sh
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
export _DEPLOY_ALL_SITES=1  # Suppresses the per-deploy reminder banner

echo "╔═════════════════════════════════════════════════════════════════╗"
echo "║  Deploying cloudscale-site-analytics to ALL sites              ║"
echo "╚═════════════════════════════════════════════════════════════════╝"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Site 1/2 — pi_wordpress (andrewbaker.ninja)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
PI_PROFILE=wordpress bash "$SCRIPT_DIR/deploy-wordpress.sh"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Site 2/2 — cs_wordpress (help.cloudscale.consulting)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
# NOTE: pi_connect() inside deploy-wordpress.sh sets PI_CONTAINER/PI_SITE_URL
# itself from the pi-connect.sh profile registry — pre-exporting them here does
# NOT override it, they get clobbered. Select the site via PI_PROFILE instead.
#
# SKIP_BUILD=1 reuses the zip site 1 already built. Without it, this second
# call runs build.sh again, which bumps the version a second time — so the two
# sites always end up one patch version apart instead of in sync.
SKIP_BUILD=1 PI_PROFILE=wordpress-help bash "$SCRIPT_DIR/deploy-wordpress.sh"

echo ""
echo "╔═════════════════════════════════════════════════════════════════╗"
echo "║  All sites deployed successfully.                              ║"
echo "╚═════════════════════════════════════════════════════════════════╝"
