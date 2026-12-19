#!/usr/bin/env bash

# workspace-name: React Admin (the framework's skeleton, with the test app)

# Installed by the React Admin plugin (plugins.sh --install react-admin); __WORKSPACE__ is the workspace it was installed into.
#
# Build an admin of React Admin, the single-page admin framework, in containers: the framework's own tool
# (create-react-admin, at a pinned release) makes the skeleton with the simple REST data provider in a generic project at
# https://<name>.ddev.site, built for production and served. With --install the test app of the step pack (posts,
# comments and authors, a session with roles, two languages, and a small REST server of its own); with --add-users its
# default accounts administrator, editor and viewer.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="react-admin";
distribution_title="React Admin";
distribution_webroot="";

ARGPARSE_DESCRIPTION="Build a ${distribution_title} project in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/react-admin/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/react-admin/args/arg-react-admin.sh || exit 1 ;

shift $#;

react_admin_build ;
