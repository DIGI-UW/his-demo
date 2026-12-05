#!/usr/bin/env bash
#
# Starts this distribution on a server behind an existing Traefik that serves the
# "websecure" entrypoint on the external "web" network.
#
# Ozone's start*.sh scripts set demo hostnames (*.docker.localhost or the host IP)
# and cannot be pointed at real domains, so this script reuses their helpers from
# utils.sh but takes hostnames and secrets from the environment instead.
#
# Required: O3_HOSTNAME, ODOO_HOSTNAME, FHIR_ODOO_HOSTNAME, OPENELIS_HOSTNAME,
#   FHIR_OPENELIS_HOSTNAME, and KEYCLOAK_HOSTNAME unless ENABLE_SSO=false.
# Any variable in ../../concatenated.env (passwords especially) can be overridden
# by exporting it before running this script.
#
set -eo pipefail
cd "$(dirname "$0")"
source utils.sh

export ENABLE_SSO="${ENABLE_SSO:-true}"
required=(O3_HOSTNAME ODOO_HOSTNAME FHIR_ODOO_HOSTNAME OPENELIS_HOSTNAME FHIR_OPENELIS_HOSTNAME)
if [ "$ENABLE_SSO" == "true" ]; then
    required+=(KEYCLOAK_HOSTNAME)
fi
for var in "${required[@]}"; do
    if [ -z "${!var}" ]; then
        echo "$ERROR $var must be set" >&2
        exit 1
    fi
done

export USE_HTTPS=true
export SERVER_SCHEME=https

setDockerComposeCLIOptions
setupDirs
exportPaths
setupProjectName

docker network inspect web >/dev/null 2>&1 || docker network create web
docker compose -p "$PROJECT_NAME" $dockerComposeOzoneCLIOptions pull
docker compose -p "$PROJECT_NAME" $dockerComposeOzoneCLIOptions up -d --build
