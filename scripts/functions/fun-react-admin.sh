#!/usr/bin/env bash

# React Admin for the Webship Workspace: make an admin with the framework's own tool
# (`create-react-admin`, the skeleton with the simple REST data provider), add the test app of the
# step pack (its resources, its session with roles, two languages, and a small REST server of its
# own), build it for production and serve it, run npm on it, add its accounts, and wire its step
# pack into the testing setup.
#
# Placed by `plugins.sh --install react-admin` in core/scripts/plugins/react-admin/functions/, where
# bootstrap sources it after the core's own functions. Everything runs in the project's container
# (DDEV by default), never on the host: the admin is in app/, its production build in app/dist, the
# server of the test app in server/ with its data in data/, and the web container serves the build
# and the API as a daemon. The router sends the project's address to it.
#
# DDEV has no project type for React Admin, so a React Admin project is recognised by a file
# (.ddev/config.react-admin.yaml, written by the builder), and four names are the ones the core's
# tools look for:
#   set_react_admin_users          the default accounts               (cmd-tools-add-users.sh <project> react-admin)
#   add_react_admin_users          write them into the app            (the same tool, and --add-users of the builder)
#   cancel_react_admin_users       remove them                        (cmd-tools-cancel-users.sh <project> react-admin)
#   testing_configure_react_admin  the step pack in the testing stack (cmd-tools-testing.sh <project>)

# The step pack a React Admin app is tested with, the release line it is required at, and where the
# test app comes from: the pack's site/ folder, from npm, or from the tarball or folder
# REACT_ADMIN_STEPS_SOURCE names.
readonly REACT_ADMIN_STEPS_PACKAGE='@webship-js/react-admin-steps';
readonly REACT_ADMIN_STEPS_VERSION='^2.0.0';

# The release of the framework and its tool an admin is made with (the release the step pack was proven on).
readonly REACT_ADMIN_DEFAULT_RELEASE='5.15.9';

# The port the app's server listens on in the web container.
readonly REACT_ADMIN_PORT='3000';

# The default accounts, the ones a scenario logs in as, each with the role of its name:
# administrator changes everything and publishes posts, editor changes posts and comments but may
# not publish a post, viewer reads. Accounts are configuration, created once in the app; a test suite
# never creates or deletes one. The account button of the admin shows the full name.
function set_react_admin_users() {
  users=(administrator editor viewer);
  local user ;
  for user in "${users[@]}" ; do
    printf -v "user_${user}_name" '%s' "${user}" ;
    printf -v "user_${user}_mail" '%s' "${user}@example.com" ;
    printf -v "user_${user}_password" '%s' 'dD.123123ddd' ;
    printf -v "user_${user}_role" '%s' "${user}" ;
    printf -v "user_${user}_fullname" '%s' "${user^}" ;
  done
}

# Is this folder a React Admin project? The builder leaves .ddev/config.react-admin.yaml in it.
function react_admin_is_project() {
  [ -f "${1}/.ddev/config.react-admin.yaml" ] ;
}

# Was the test app of the step pack added (--install)? It brings server/server.mjs.
function react_admin_is_installed() {
  [ -f "${1}/server/server.mjs" ] ;
}

# Go to the project a tool was asked about, or say why not.
function react_admin_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! react_admin_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a React Admin project (it has no .ddev/config.react-admin.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# What the container tool is told about the admin: the router sends the project's address to the
# app's server on port 3000, which the web container runs as a daemon. The web container is capped at
# 1 GB (the production build needs about 350 MB).
function react_admin_write_ddev_config() {
  local project_path="$1" release="$2";
  mkdir -p "${project_path}/.ddev" || return 1 ;
  cat > "${project_path}/.ddev/config.react-admin.yaml" <<YAMLEOF
# React Admin in this project. Written by the React Admin builder of the workspace; build again
# rather than editing by hand. The web container serves no files of its own: the router sends ports
# 80 and 443 of the project's address to the app's server on port ${REACT_ADMIN_PORT}, which the web
# container runs as a daemon.
web_extra_exposed_ports:
  - name: admin
    container_port: ${REACT_ADMIN_PORT}
    http_port: 80
    https_port: 443
web_extra_daemons:
  - name: admin
    command: "bash /var/www/html/.ddev/react-admin-serve.sh"
    directory: /var/www/html
web_environment:
  - REACT_ADMIN_RELEASE=${release}
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.react-admin-memory.yaml" <<'YAMLEOF'
# A memory cap, so a build on a shared machine never takes more than its share.
# Written by the React Admin builder of the workspace.
services:
  web:
    mem_limit: 1g
YAMLEOF
  cat > "${project_path}/.ddev/react-admin-serve.sh" <<'SHEOF'
#!/usr/bin/env bash
# Serves the production build of the admin (app/dist) on port 3000: with the server of the test app
# (its REST API and its data in data/) when the app has it, else with the preview server of the
# skeleton's build tool. It waits for the build rather than fail. Written by the React Admin builder
# of the workspace.
cd /var/www/html && [ -f app/dist/index.html ] || { sleep 5; exit 1; }
if [ -f server/server.mjs ]; then
  export PORT=3000 DIST=/var/www/html/app/dist DATA=/var/www/html/data
  exec node server/server.mjs
fi
cd app && exec npx vite preview --host 0.0.0.0 --port 3000 --strictPort
SHEOF
  chmod +x "${project_path}/.ddev/react-admin-serve.sh" ;
}

# A command in the web container, with stdin closed: an open stdin pipe keeps some tools waiting for
# input when a builder runs in the background.
function react_admin_exec() {
  ddev exec "$*" < /dev/null ;
}

# The release of the framework in the project.
function react_admin_release() {
  react_admin_exec "node -p \"require('/var/www/html/app/node_modules/react-admin/package.json').version\"" 2>/dev/null | tr -d '\r' ;
}

# Start the app's server again.
function react_admin_restart() {
  ddev exec "supervisorctl restart webextradaemons:admin >/dev/null 2>&1; true" < /dev/null ;
}

# Wait until the app answers on its own port.
function react_admin_wait() {
  local attempt ;
  for attempt in $(seq 1 90) ; do
    if ddev exec "curl -fsS -o /dev/null http://127.0.0.1:${REACT_ADMIN_PORT}/" < /dev/null > /dev/null 2>&1 ; then
      return 0 ;
    fi
    sleep 2 ;
  done
  echo "The app did not answer; the last lines of the web container:" ;
  ddev logs -s web --tail 40 < /dev/null 2>&1 | tail -40 ;
  return 1 ;
}

# The test app of the step pack (its site/ folder) into .webship-test-app/ of the project: from the
# tarball or folder REACT_ADMIN_STEPS_SOURCE names, else from npm at the release line of this plugin
# (npm runs in the web container).
function react_admin_fetch_test_app() {
  local project_path="$1" dir="$1/.webship-test-app" ;
  rm -rf "${dir}" && mkdir -p "${dir}" || return 1 ;
  if [ -n "${REACT_ADMIN_STEPS_SOURCE:-}" ] && [ -d "${REACT_ADMIN_STEPS_SOURCE}/site" ] ; then
    cp -a "${REACT_ADMIN_STEPS_SOURCE}/site/." "${dir}/" || return 1 ;
  elif [ -n "${REACT_ADMIN_STEPS_SOURCE:-}" ] && [ -f "${REACT_ADMIN_STEPS_SOURCE}" ] ; then
    tar -xzf "${REACT_ADMIN_STEPS_SOURCE}" -C "${dir}" --strip-components=2 package/site || return 1 ;
  else
    ddev exec "cd /tmp && rm -f webship-js-react-admin-steps-*.tgz && npm pack --silent '${REACT_ADMIN_STEPS_PACKAGE}@${REACT_ADMIN_STEPS_VERSION}' > /dev/null && tar -xzf webship-js-react-admin-steps-*.tgz -C /var/www/html/.webship-test-app --strip-components=2 package/site && rm -f webship-js-react-admin-steps-*.tgz" < /dev/null || return 1 ;
  fi
  [ -f "${dir}/server/server.mjs" ] || { echo "The test app of ${REACT_ADMIN_STEPS_PACKAGE} has no server/server.mjs." ; return 1 ; } ;
}

# Add the test app of the step pack over the skeleton: its source (app/src), its server and its seed
# data (server/), its tools (bin/), and the French messages of the framework.
function react_admin_add_test_app() {
  local project_path="$1" release="$2" ;
  react_admin_fetch_test_app "${project_path}" || { echo "The test app could not be fetched from ${REACT_ADMIN_STEPS_PACKAGE}." ; return 1 ; } ;
  react_admin_exec "cd /var/www/html/app && npm install --no-audit --no-fund --save-exact ra-language-french@${release}" || return 1 ;
  cp -a "${project_path}/.webship-test-app/app/." "${project_path}/app/" || return 1 ;
  rm -rf "${project_path}/server" "${project_path}/bin" ;
  cp -a "${project_path}/.webship-test-app/server" "${project_path}/.webship-test-app/bin" "${project_path}/" || return 1 ;
  rm -rf "${project_path}/.webship-test-app" ;
}

# Build the admin for production (vite build) and serve the build.
function react_admin_build_and_serve() {
  echo "Building the admin for production (vite build)." ;
  react_admin_exec 'cd /var/www/html/app && npx vite build' || { echo "The production build failed." ; return 1 ; } ;
  react_admin_restart ;
  react_admin_wait ;
}

# Build a React Admin app from nothing: the container, the skeleton of the framework's tool at a
# pinned release, and with --install the test app of the step pack, built for production and served
# (with its accounts when asked for).
function react_admin_build() {
  trim_project_name ;
  local release="${ADMIN_VERSION:-${REACT_ADMIN_DEFAULT_RELEASE}}" ;
  if ! [[ "${release}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ; then
    echo "--admin-version takes a release of the framework such as ${REACT_ADMIN_DEFAULT_RELEASE}, not \"${release}\"." ;
    exit 1 ;
  fi
  if ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] ; then
    echo "The project name \"${PROJECT_NAME}\" must be small letters, digits and dashes: it is the host name of the app." ;
    exit 1 ;
  fi
  if [ "${ADD_USERS}" == 'yes' ] && [ "${INSTALL}" != 'yes' ] ; then
    echo "--add-users needs --install: the accounts live in the test app." ;
    exit 1 ;
  fi
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  # A generic web server with no database container: the app's own server answers.
  ddev config --project-type=generic --webserver-type=generic --docroot="" --project-name=${PROJECT_NAME} \
    --omit-containers=db --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  react_admin_write_ddev_config "${project_path}" "${release}" || exit 1 ;
  ddev_up start -y || exit 1 ;

  echo "Making the admin with the framework's tool (create-react-admin ${release}, the simple REST data provider)." ;
  react_admin_exec "cd /var/www/html && rm -rf app && npx -y create-react-admin@${release} app --data-provider simple-rest --auth-provider none --resource skip --install skip" \
    || { echo "The framework's tool could not make the admin." ; exit 1 ; } ;
  react_admin_exec "cd /var/www/html/app && npm install --no-audit --no-fund --save-exact react-admin@${release} ra-data-simple-rest@${release}" || exit 1 ;

  if [ "${INSTALL}" == 'yes' ] ; then
    react_admin_add_test_app "${project_path}" "${release}" || exit 1 ;
    # The page of the skeleton, with the title of the test app and without the web fonts of a hosted font service.
    python3 - "${project_path}/app/index.html" <<'PYEOF' || exit 1
import re, sys
path = sys.argv[1]
page = open(path).read()
page = re.sub(r'<title>.*?</title>', '<title>Webship test admin</title>', page)
page = re.sub(r'\s*<link rel="preconnect"[^>]*/>\s*<link\s+href="https://fonts\.googleapis\.com[^>]*/>', '', page, flags=re.S)
open(path, 'w').write(page)
PYEOF
  fi
  react_admin_build_and_serve || exit 1 ;

  if [ "${INSTALL}" == 'yes' ] ; then
    if [ "${ADD_USERS}" == 'yes' ] ; then
      set_react_admin_users ;
      add_react_admin_users || exit 1 ;
      cd "${project_path}" || exit 1 ;
    fi
    echo "${doc_name} ${PROJECT_NAME} has been built and is served: React Admin $(react_admin_release), the test app of ${REACT_ADMIN_STEPS_PACKAGE}, a production build." ;
  else
    echo "${doc_name} ${PROJECT_NAME} has been built and is served: React Admin $(react_admin_release), the skeleton as it comes (it has no data provider address yet)." ;
  fi
  echo "Go to https://${PROJECT_NAME}.ddev.site" ;

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# Write the accounts into the test app: bin/accounts.mjs reads a file only its owner may read (and
# deletes it), so the password never goes on a command line; it keeps a hash only. $1 is add or cancel.
function react_admin_write_accounts() {
  local action="$1" user n m g f list="" first p ;
  if [ "${action}" == 'cancel' ] ; then
    for user in "${users[@]}" ; do n="user_${user}_name"; list="${list} ${!n}" ; done
    react_admin_exec "cd /var/www/html && node bin/accounts.mjs remove${list}" ;
    return $? ;
  fi
  for user in "${users[@]}" ; do
    n="user_${user}_name"; m="user_${user}_mail"; g="user_${user}_role"; f="user_${user}_fullname";
    list="${list:+${list},}{\"username\":\"${!n}\",\"email\":\"${!m}\",\"fullName\":\"${!f:-${!n}}\",\"role\":\"${!g:-${user}}\"}" ;
  done
  first="${users[0]}" ; p="user_${first}_password" ;
  local password_json ;
  password_json="$(printf '%s' "${!p}" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))')" ;
  (umask 077 ; printf '{"password":%s,"accounts":[%s]}\n' "${password_json}" "${list}" > .ddev/react-admin-accounts.json) || return 1 ;
  react_admin_exec 'cd /var/www/html && node bin/accounts.mjs add .ddev/react-admin-accounts.json' ;
  local rc=$? ;
  rm -f .ddev/react-admin-accounts.json ;
  return ${rc} ;
}

# Write the default accounts into the app; an account that is there already gets its name, role and
# password back. The app must have the test app (--install).
function add_react_admin_users() {
  react_admin_enter_project || return 1 ;
  if ! react_admin_is_installed . ; then
    echo "${doc_name}/${PROJECT_NAME} was built without --install: it has no test app, so no accounts." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 1 ;
  fi
  local user m n g ;
  for user in "${users[@]}" ; do
    n="user_${user}_name"; m="user_${user}_mail"; g="user_${user}_role";
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!n}";
    echo "          Email: ${!m}";
    echo "           Role: ${!g:-${user}}";
    echo " ================================================================= ";
  done
  echo "The password is the workspace's shared test password." ;
  react_admin_write_accounts add ;
  local rc=$? ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${rc} ;
}

# Remove the default accounts from the app.
function cancel_react_admin_users() {
  react_admin_enter_project || return 1 ;
  if ! react_admin_is_installed . ; then
    echo "${doc_name}/${PROJECT_NAME} was built without --install: it has no test app, so no accounts." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 1 ;
  fi
  react_admin_write_accounts cancel ;
  local rc=$? ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${rc} ;
}

# The core's cmd-tools-cancel-users.sh looks for cancel_<list>_users with the list's name as given
# (react-admin), while cmd-tools-add-users.sh turns its dashes into underscores: this name answers the
# first until the core does the same for both.
function cancel_react-admin_users() {
  cancel_react_admin_users ;
}

# What the test app holds, one line each: the accounts (user name, role) and the records of each resource.
function react_admin_counts() {
  react_admin_exec 'cd /var/www/html && node bin/counts.mjs' ;
}

# What cmd-tools-react-admin-cli.sh does: the first of --npm, --build, --restart, --logs, --counts,
# --add-users, --cancel-users that was asked for; with none of them, what the app is.
function react_admin_cli_tool() {
  trim_project_name ;
  react_admin_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || exit 1 ;
  fi

  if [ ! "${NPM}" == '_none_' ] ; then
    # Unquoted on purpose: --npm "ls react-admin" is a command and its arguments.
    react_admin_exec "cd /var/www/html/app && npm ${NPM}" ;
    exit $? ;
  fi

  if [ "${BUILD}" == 'yes' ] ; then
    react_admin_build_and_serve || exit 1 ;
    echo "React Admin $(react_admin_release): the new production build is served at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${RESTART}" == 'yes' ] ; then
    react_admin_restart ;
    react_admin_wait || exit 1 ;
    echo "React Admin $(react_admin_release): served again at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${LOGS}" == 'yes' ] ; then
    ddev logs -s web --tail 100 < /dev/null ;
  elif [ "${COUNTS}" == 'yes' ] ; then
    if ! react_admin_is_installed . ; then echo "${doc_name}/${PROJECT_NAME} was built without --install: it has no test app." ; exit 1 ; fi
    react_admin_counts || exit 1 ;
  elif [ "${ADD_USERS}" == 'yes' ] ; then
    set_react_admin_users ;
    add_react_admin_users || exit 1 ;
  elif [ "${CANCEL_USERS}" == 'yes' ] ; then
    set_react_admin_users ;
    cancel_react_admin_users || exit 1 ;
  else
    echo "${doc_name}/${PROJECT_NAME}: React Admin $(react_admin_release) at https://${PROJECT_NAME}.ddev.site" ;
    echo "" ;
    if react_admin_is_installed . ; then echo "Test app: ${REACT_ADMIN_STEPS_PACKAGE}" ; else echo "Test app: none (the skeleton only)" ; fi
    if [ -f app/dist/index.html ] ; then
      echo "Production build: app/dist, built $(date -r app/dist/index.html '+%Y-%m-%d %H:%M')" ;
    else
      echo "Production build: none yet; build it with --build" ;
    fi
    echo "Served: $(ddev exec "curl -fsS -o /dev/null http://127.0.0.1:${REACT_ADMIN_PORT}/" < /dev/null > /dev/null 2>&1 && echo 'answering' || echo 'not answering: serve it again with --restart, or build it with --build')" ;
    if react_admin_is_installed . && [ -f data/db.json ] ; then
      echo "Holds:" ;
      react_admin_counts ;
    fi
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of a React Admin project. The core's testing_configure calls this
# in the project folder once webship-js is scaffolded and before the dependencies are installed; for a
# project that is not React Admin it changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own,
# gives cucumber.js the tags that keep the pack's assertions that must fail out of a normal run, and
# the users registry of the default accounts (a handle a scenario reads, mapped to an account and the
# name the admin shows for it), and writes a first feature when the project has none of its own. Every
# part is skipped when it is already there, so a second run adds what the first missed and never resets
# a suite. The suite is the project's (its package.json, cucumber.js and tests/ are next to app/, not in
# it).
function testing_configure_react_admin() {
  local project_path="$1";
  react_admin_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  React Admin: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the React Admin step pack (${REACT_ADMIN_STEPS_PACKAGE} ${REACT_ADMIN_STEPS_VERSION}).";
  set_react_admin_users ;
  local registry="" user user_fullname user_password ;
  for user in "${users[@]}" ; do
    user_fullname="user_${user}_fullname"; user_password="user_${user}_password";
    registry="${registry}${user}|${!user_fullname}|${!user_password}"$'\n' ;
  done

  local site_name ;
  site_name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "${project_path}/.ddev/config.yaml" | head -n 1)" ;

  python3 - "${project_path}" "${REACT_ADMIN_STEPS_PACKAGE}" "${REACT_ADMIN_STEPS_VERSION}" 'CMS' "${registry}" "https://${site_name:-${PROJECT_NAME}}.ddev.site" <<'PYEOF' || return 1
import json, re, sys

project, pack, version, prefix, registry, address = sys.argv[1:7]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=4) + '\n')
    print('  package.json: %s %s' % (pack, version))

cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  cucumber.js: the step definitions of %s' % pack)

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  cucumber.js: the tags that keep the assertions that must fail out of a normal run')

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the users registry to.")
pad = world.group(1) + '  '
additions = []
if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
    rows = [r.split('|') for r in registry.splitlines() if r.strip()]
    additions += [
        pad + "// The users registry: a handle a scenario reads, mapped to an account of the app and the name its account",
        pad + "// button shows (the default accounts: cmd-tools-react-admin-cli.sh --add-users). Override one with",
        pad + "// %s_<HANDLE>_USERNAME, _NAME and _PASSWORD." % prefix,
        pad + "users: {",
    ]
    for handle, name, password in rows:
        env = '%s_%s' % (prefix, handle.upper())
        additions.append(pad + "  %s: { username: process.env.%s_USERNAME || '%s', name: process.env.%s_NAME || '%s', password: process.env.%s_PASSWORD || '%s' }," % (handle, env, handle, env, name, env, password))
    additions.append(pad + "},")
    print('  cucumber.js: the users registry (%s)' % ', '.join(r[0] for r in rows))
if additions:
    src = src[:world.end()] + '\n' + '\n'.join(additions) + src[world.end():]

# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the site's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  cucumber.js: the address of the site (%s)' % address)

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the app yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/react-admin/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the login, the accounts in their roles, a list and a change" ;
  fi

  # The scenarios log in as the default accounts: make sure an app with the test app has them.
  if react_admin_is_installed "${project_path}" ; then
    if ( cd "${project_path}" && react_admin_write_accounts add > /dev/null 2>&1 ) ; then
      echo "  the default accounts are in the app (${users[*]})" ;
    else
      echo "  the default accounts could not be written: add them with cmd-tools-react-admin-cli.sh ${PROJECT_NAME:-<name>} --add-users" ;
    fi
  else
    echo "  the app was built without --install: it has no test app, and the step pack's scenarios need it" ;
  fi
}
