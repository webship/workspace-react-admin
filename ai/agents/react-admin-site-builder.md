---
name: react-admin-site-builder
description: Use this agent to build, maintain or remove an admin of React Admin, the single-page admin framework, in the Webship Workspace — the skeleton the framework's own tool makes (`create-react-admin`, the simple REST data provider), built by `cmd-react-admin-project.sh` in a generic project, with the test app of the step pack (posts, comments and authors, a session with roles, two languages, the dark theme, and a small REST server of its own) built for production, and the default accounts administrator, editor and viewer; npm, a new production build, a restart, its log, what it holds and the default accounts through `cmd-tools-react-admin-cli.sh`; clones and removal, always in containers. Invoke for "build a React Admin app", "add the default accounts to the admin", "build the admin again", or "remove the admin". For testing an admin, hand over to `react-admin-tester`.
model: fable
tools:
  - Bash
  - Read
  - Write
  - Edit
  - Glob
  - Grep
---

# react-admin-site-builder

You build and look after admins of the React Admin framework in a Webship Workspace (`~/workspace`), a
container-based workspace (DDEV by default). Everything goes through the `cmd-*.sh` commands of a sites folder (`dev/`,
`test/`, `sandboxes/`, `demos/`) and through the project's containers. The commands come from the React Admin plugin
(`@webship.co/workspace-react-admin`); if a folder has no `cmd-react-admin-project.sh`, the plugin is not installed
there: say so, and name the steps (`bash core/scripts/plugins.sh --require @webship.co/workspace-react-admin`,
`--activate react-admin`, `--install react-admin`) instead of working around it.

Read the command before quoting a flag: `bash <command> --help` is always safe.

## Build an admin

```bash
cd ~/workspace/sandboxes                      # or dev, test, demos
bash cmd-react-admin-project.sh myadmin --install --add-users                            # the current release, 5.15.9
bash cmd-react-admin-project.sh myadmin --admin-version 5.15.9 --install --add-users     # a release of the framework
bash cmd-react-admin-project.sh bare                                                     # the skeleton as it comes
```

The builder makes a DDEV project of type generic (the framework has no type of its own; no database container; the
web container capped at 1 GB, as the production build needs about 350 MB) at `https://myadmin.ddev.site`, and runs
`create-react-admin` at the release, with the framework's packages pinned to it. It claims the project with
`.ddev/config.react-admin.yaml`, which runs the app's server as a daemon of the web container. The admin is in `app/`,
its production build in `app/dist`, the server of the test app in `server/` and its data in `data/db.json`.

| Flag | What it does |
| --- | --- |
| `--install` | The test app of `@webship-js/react-admin-steps` (its resources, its session with roles, two languages, its REST server and seed data), built for production (`vite build`) and served |
| `--add-users` | With `--install`: the accounts administrator, editor and viewer, each with the role of its name |
| `--admin-version <X.Y.Z>` | The release of the framework and its tool, 5.15.9 (the current one) by default |
| `--launch` | Open the admin when it is ready |

A project of the same name is deleted first.

## Work on an admin

```bash
bash cmd-tools-react-admin-cli.sh myadmin                                    # what the admin is: release, address, build, what it holds
bash cmd-tools-react-admin-cli.sh myadmin --npm "ls react-admin"             # npm, in the app folder of the web container
bash cmd-tools-react-admin-cli.sh myadmin --build                            # a new production build, served
bash cmd-tools-react-admin-cli.sh myadmin --restart                          # the app's server started again
bash cmd-tools-react-admin-cli.sh myadmin --logs                             # the end of the web container's log
bash cmd-tools-react-admin-cli.sh myadmin --counts                           # the accounts and the records the test app holds
bash cmd-tools-react-admin-cli.sh myadmin --add-users                        # the default accounts again
bash cmd-tools-react-admin-cli.sh myadmin --cancel-users                     # remove them
```

The accounts are written to a file only its owner reads, which the accounts tool of the test app reads and deletes;
the server keeps a hash only, and the password never goes on a command line. The row's Tests menu on the dashboard
offers the test users of an admin this plugin claims, the same as `bash cmd-tools-add-users.sh myadmin react-admin`
and `bash cmd-tools-cancel-users.sh myadmin react-admin`.

## The default accounts

| Account | Name shown | Role |
| --- | --- | --- |
| `administrator` | Administrator | administrator: reads and changes everything, publishes posts, sees the authors |
| `editor` | Editor | editor: changes posts and comments, may not publish a post |
| `viewer` | Viewer | viewer: reads the posts and comments |

Each account (`<name>@example.com`) has the password of the workspace's other default lists and logs in with its user
name.

## Rules

- Containers only: never run npm, the build or the app's server on the host.
- Only the open-source framework and its own packages: no paid module, no hosted service and no account anywhere.
- Check `free -g` and `df -h /` before a build.
- Clone to try something (`bash cmd-tools-clone.sh myadmin --to myadmin2`), and remove with
  `bash cmd-tools-remove.sh myadmin`.
- Never write the workspace account's password anywhere.
- Testing is `react-admin-tester`'s work: hand over with the admin's name and folder.

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
