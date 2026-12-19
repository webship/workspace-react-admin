# @webship.co/workspace-react-admin

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-react-admin) · [GitHub](https://github.com/webship/workspace-react-admin) · [Issues](https://github.com/webship/workspace-react-admin/issues) · [Releases](https://github.com/webship/workspace-react-admin/releases) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

React Admin for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder that makes a real
admin of React Admin, the single-page admin framework, in containers (the skeleton the framework's own tool makes,
and the test app of the step pack: posts, comments and authors, a session with roles, two languages and the dark
theme, with a small REST server of its own, built for production), a tool that runs npm, the build and the accounts
on an admin, the default accounts in their roles, the [React Admin step pack](https://github.com/webship/react-admin-steps)
wired into the workspace's testing setup, and its AI items (two agents, a skill, a command and two prompts), each
listed in the workspace folder of its kind.

The workspace is container-based (DDEV by default): a React Admin app is a row like any other, so the row menus the
core draws (start, stop, launch, clone, remove, tests) work on it unchanged. The plugin claims its apps with a file of
its own (`.ddev/config.react-admin.yaml`), so the Tests menu of the row offers the plugin's test users (see
[The default accounts](#the-default-accounts)).

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`, and runs its app the way the
workspace's other JavaScript framework plugins do: a generic project whose web container serves the app as a daemon.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-react-admin --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate react-admin --with-needs                        # plugins.react-admin in settings.yml
bash core/scripts/plugins.sh --install react-admin                                      # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure react-admin                                    # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require react-admin --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is idempotent.
`--uninstall` removes what it placed; an AI item you edited stays. `--remove react-admin` then takes the package out of
the dashboard.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-react-admin-project.sh`, `cmd-tools-react-admin-cli.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `react-admin-site-builder`, `react-admin-tester` | `ai-agents/` |
| The skill `react-admin-scenarios` | `ai-skills/` |
| The command `/react-admin-test` | `ai-commands/` |
| The prompts `react-admin-build-and-test`, `react-admin-scenarios-for-an-area` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate react-admin --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install react-admin
```

Everything the builder runs for an app runs in containers, through the container tool the workspace already needs:
the framework's tool (`create-react-admin`), npm (which also fetches the test app from the step pack's package), the
production build and the app's server run in the web container. The plugin asks for no command of its own on the
machine. Its apps run on DDEV, the workspace's default runtime; the builder does not offer the other runtimes of the
workspace yet.

An app is one web container with Node.js 24, capped at 1 GB (the production build needs about 350 MB; the running app
about 100 MB), and no database container: the test app keeps its data in a JSON file of the project.

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-react-admin-project.sh` | The builder, in the Build list as **React Admin (the framework's skeleton, with the test app)**, installed into every sites folder |
| `commands/cmd-tools-react-admin-cli.sh` | The run of an app: what the app is, npm in its app folder, a new production build, a restart, its log, what it holds, the default accounts |
| `scripts/functions/fun-react-admin.sh` | The bash functions behind both, sourced by bootstrap once installed; the names the core's tools look for (`set_react_admin_users`, `add_react_admin_users`, `cancel_react_admin_users`, `testing_configure_react_admin`) |
| `scripts/args/arg-react-admin.sh`, `arg-react-admin-cli.sh` | Their argparse; the Build form draws the builder's flags from the first |
| `testing/site.feature` | The first feature an app gets when testing is set up |
| `ai/agents/react-admin-site-builder.md` | The agent that builds and maintains admins with these commands |
| `ai/agents/react-admin-tester.md` | The agent that writes and runs scenarios with the React Admin step pack |
| `ai/skills/react-admin-scenarios/` | The skill: the step pack's phrases by area, the traps found on a real admin, three example features |
| `ai/commands/react-admin-test.md` | The slash command `/react-admin-test <site>`: set up, match every step, run, report |
| `ai/prompts/react-admin-build-and-test.md`, `react-admin-scenarios-for-an-area.md` | Two prompts: whole launch commands for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about React Admin here |
| `features/react-admin.feature` | Scenarios for the dashboard's own browser suite |

The test app itself (`site/` of `@webship-js/react-admin-steps`) is not copied here: the builder takes it from the step
pack's package at the release line it pins (`^2.0.0`), so the app the workspace builds is the one the pack's CI proves.
`REACT_ADMIN_STEPS_SOURCE=<a package tarball or a checkout of the pack>` takes it from there instead.

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## What is different from a CMS

A framework ships no fixed screens, and DDEV has no project type for this one. The plugin keeps the shape of the
reference and changes only this:

| | WordPress (the reference) | React Admin |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=generic --webserver-type=generic`, no database container |
| Recognised by | The DDEV project type | The file `.ddev/config.react-admin.yaml`: the app's server as a daemon of the web container, the router's port, the release, and the plugin's claim on the project |
| Getting the code | `wp core download` | `create-react-admin` at the release (the simple REST data provider) in the web container, with the framework's packages pinned to it |
| Install | `wp core install` | `--install` adds the test app of the step pack (its resources, its session with roles, English and French, its REST server and seed data), then `vite build` |
| Database | MariaDB | None: the server of the test app keeps its data in `data/db.json` of the project |
| Accounts | WP-CLI | A file only its owner reads, which the accounts tool of the test app reads and deletes; the server keeps a hash only (never on a command line) |
| Removing it | `ddev delete` | The same |
| Tests menu of the row | Reads the project type | The plugin's claim: the core offers the plugin's test users (`react-admin`) |

No public domain and no account anywhere: the app answers at `https://<name>.ddev.site` through the container tool's
router. React Admin is under the MIT licence; its paid modules are not used.

## Users and roles

The accounts the plugin makes in the test app, the ones a scenario logs in as.

| User | Role | What they can do |
| --- | --- | --- |
| `administrator` | administrator | Read and change everything, publish posts, see the authors |
| `editor` | editor | Read the posts and comments, change them, but not publish a post |
| `viewer` | viewer | Read the posts and comments |

## The commands

Run them from a sites folder. `--help` is safe on both.

### Build an app

```bash
cd ~/workspace/dev
bash cmd-react-admin-project.sh reactadminsite --install --add-users                            # the current release, 5.15.9
bash cmd-react-admin-project.sh reactadminsite --admin-version 5.15.9 --install --add-users     # a release of the framework
bash cmd-react-admin-project.sh reactadminbare                                                  # the skeleton as it comes
```

| Flag | What it does |
| --- | --- |
| `--install` | The test app of the step pack: posts, comments and authors, a session with roles, English and French, the dark theme, and its REST server with seed data (13 posts, 6 comments, 3 authors); built for production and served. Without it the skeleton as it comes, built and served by the build tool's preview server |
| `--add-users` | With `--install`: the accounts administrator, editor and viewer |
| `--admin-version <X.Y.Z>` | The release of the framework and its tool, `5.15.9` (the current one) by default |
| `--launch` | Open the admin when it is ready |

The admin answers at `https://reactadminsite.ddev.site`. A project of the same name is deleted first. A build takes
about two minutes (npm, then the production build).

### Work on an app

```bash
bash cmd-tools-react-admin-cli.sh reactadminsite                           # release, address, build, what it holds
bash cmd-tools-react-admin-cli.sh reactadminsite --npm "ls react-admin"    # npm in the app folder of the web container
bash cmd-tools-react-admin-cli.sh reactadminsite --build                   # a new production build, served
bash cmd-tools-react-admin-cli.sh reactadminsite --restart                 # the app's server started again
bash cmd-tools-react-admin-cli.sh reactadminsite --logs                    # the end of the web container's log
bash cmd-tools-react-admin-cli.sh reactadminsite --counts                  # the accounts and the records the test app holds
bash cmd-tools-react-admin-cli.sh reactadminsite --add-users               # the default accounts again
bash cmd-tools-react-admin-cli.sh reactadminsite --cancel-users            # remove them
```

A value of `--npm` that starts with a dash is joined to the flag with `=`, or the tool takes it for an option of its
own.

### The default accounts

| Account | Name shown | Role | Handle in the tests |
| --- | --- | --- | --- |
| `administrator` | Administrator | administrator: everything, publishes posts | `administrator` |
| `editor` | Editor | editor: changes posts and comments, not publish | `editor` |
| `viewer` | Viewer | viewer: reads | `viewer` |

Each account (`<name>@example.com`) has the password of the workspace's other default lists and logs in with its user
name. They are written to a file only its owner reads, which the accounts tool of the test app reads and deletes; the
server keeps a hash only (never on a command line). **Cancel** removes them, and ends their sessions. They are for
local apps and for tests.

The row's Tests menu offers **Add the test users** and **Cancel the test users** for an app this plugin claims: they
run the same list as

```bash
bash cmd-tools-add-users.sh reactadminsite react-admin       # the core's tool, with the plugin's list
bash cmd-tools-cancel-users.sh reactadminsite react-admin
```

An app built without `--install` has not the test app: the tools say so and change nothing.

### Test an app

```bash
bash cmd-tools-testing.sh reactadminsite                  # webship-js, the step pack, the users registry, a first feature
bash cmd-tools-testing.sh reactadminsite --run            # run the suite in the container
bash cmd-tools-testing.sh reactadminsite --run --path tests/features/site.feature
```

`cmd-tools-testing.sh` is the workspace's own. For a React Admin app it also adds `@webship-js/react-admin-steps` to
`package.json`, lists its step definitions in `cucumber.js` after webship-js's own, writes the users registry (the
handles above with the name the account button shows, overridable with `CMS_<HANDLE>_USERNAME`, `_NAME` and
`_PASSWORD`), the tags that keep the pack's assertions that must fail out of a normal run, and the app's address in
place of the starter's `http://localhost:8080`. It places `tests/features/site.feature` when the project has none, and
makes sure the default accounts are in an app with the test app. Run it again and it adds what is missing and keeps
what you changed.

A scenario of your own reads like this one, from the step pack's phrases (the skill `react-admin-scenarios` lists them
by area):

```gherkin
Feature: The posts
  Scenario: The server undoes a change it refuses
    Given I am a logged in user with the "editor" user
    When I open "Posts" in the menu
    And I add the filter "Status"
    And I set the filter "Status" to "Draft"
    And I select the row "Planning a weekend trip"
    And I apply the bulk action "Publish"
    Then the change should be waiting for the server
    When I wait for the change to reach the server
    Then I should see the error notification "Only an administrator may publish a post."
    And the row "Planning a weekend trip" should show "draft" in the "Status" column
```

`tests/features/site.feature` and the features of the step pack pass on an app built with `--install --add-users`.

## The AI items

`ai/` in the package holds one folder per kind, the manifest's `ai` block names each item, and `--install` places
it in the workspace folder of that kind.

| Kind | Item | Use it to |
| --- | --- | --- |
| Agent | `react-admin-site-builder` | Build, maintain or remove an admin with the commands above, in containers only |
| Agent | `react-admin-tester` | Set the testing stack up, look at the admin in the Playwright MCP browser first, write scenarios from the pack's steps and run them; it never creates an account in a suite and never writes a platform name into a step phrase |
| Skill | `react-admin-scenarios` | Write a scenario from phrases that exist: the pack's steps by area, the handles of the users registry, the traps found on a real admin, and three features that pass on an admin with the test app and the default accounts |
| Command | `/react-admin-test <site> [feature or @tag]` | Run the suite of an app from inside a session: set up when missing, match every step, run, report what failed and why |
| Prompt | `react-admin-build-and-test` | Start a session that builds an app, says what it is, sets the testing stack up and runs the first feature |
| Prompt | `react-admin-scenarios-for-an-area` | Start a session that writes and runs the scenarios of one area of an app |

After `--install` each is in its folder on the dashboard. **Install** there puts an agent, a skill or a command
into Claude Code (`~/.claude/agents`, `~/.claude/skills`, `~/.claude/commands`), or from the command line:

```bash
cd ~/workspace/ai-agents   && bash cmd-tools-ai-items.sh react-admin-tester --install
cd ~/workspace/ai-skills   && bash cmd-tools-ai-items.sh react-admin-scenarios --install
cd ~/workspace/ai-commands && bash cmd-tools-ai-items.sh react-admin-test --install
```

A prompt is not installed: it is the whole `claude …` launch command of a new session, and the dashboard's
**New screen** form lists it as a template. By hand, fill the placeholders in and run the command of the file from
the folder it names.

The items are written for any AI CLI, with Claude Code as the default shape: the frontmatter and the file layout
are Claude Code's, the body of each item is plain Markdown that names no tool or feature of one CLI, a command says
in words what its arguments are, and the text between the triple quotes of a prompt can be given to another AI CLI
as it is.

Every step phrase the items show is checked against the definitions of the step pack and of webship-js
(`tests/fixtures/step-definitions.txt`), and every command and flag against the plugin's own.

## Develop it

```bash
npm install     # builds dist/ (TypeScript)
npm run lint
npm test        # the manifest, the commands, the AI items, the functions against a scaffolded project
```

CI runs the same on Node.js 24 and 26, parses every shell script, and runs the plugin's `features/react-admin.feature`
against a dashboard with this plugin installed (`webship/workspace/.github/workflows/plugin-browser-suite.yml`).

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.
