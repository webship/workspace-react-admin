#!/usr/bin/env bash

# Installed by the React Admin plugin (plugins.sh --install react-admin); __WORKSPACE__ is the workspace it was installed into.
#
# The tools of a React Admin app of this workspace, in its container: what the app is, npm in its app folder, a new
# production build, a restart, the log, what the test app holds, and the default accounts.

# Bootstrap.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

distribution_name="react-admin";

ARGPARSE_DESCRIPTION="The tools of a React Admin app of __WORKSPACE__: status, npm, the production build, the log, the default accounts"
source ${WORKSPACE_SCRIPTS}/plugins/react-admin/args/arg-react-admin-cli.sh || exit 1 ;

shift $#;

react_admin_cli_tool ;
