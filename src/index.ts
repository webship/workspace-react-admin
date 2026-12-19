/**
 * React Admin for Webship Workspace: a platform plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the CLI tool in the sites
 * folders, their functions and argparse under core/scripts/plugins/react-admin/ (with the first feature of an app), and its
 * AI items (ai/ in this package) in the folder of their kind: the agents in AI Agents, the skill in AI Skills, the
 * command in AI Commands, the prompts in AI Prompts. The dashboard needs nothing drawn for it: the builder is in the
 * Build list because it is a cmd-*-project.sh, the row menus are the core's, the AI items are listed like any other.
 * What register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/**
 * The plugin's name. A React Admin app is a DDEV project of type generic: the plugin claims it with
 * .ddev/config.react-admin.yaml, and the core's tools call its functions under react_admin.
 */
export const PLATFORM = 'react-admin';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-react-admin-project.sh', 'cmd-tools-react-admin-cli.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['react-admin-site-builder', 'react-admin-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['react-admin-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['react-admin-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['react-admin-build-and-test', 'react-admin-scenarios-for-an-area'];

/** What the assistant is told about React Admin in this workspace. */
export function assistantContext(): string {
  return [
    'React Admin (a plugin, @webship.co/workspace-react-admin): an admin is built with',
    '`bash cmd-react-admin-project.sh <name> --install --add-users` from a sites folder (dev, test, sandboxes, demos):',
    'the framework\'s own tool (create-react-admin, release 5.15.9 by default, with `--admin-version`)',
    'makes the skeleton with the simple REST data provider in a DDEV project of type generic (the web container capped at 1 GB), built for production and served at https://<name>.ddev.site.',
    '`--install` adds the test app of the step pack @webship-js/react-admin-steps (posts, comments and authors, a session with roles, English and French, the dark theme,',
    'and a small REST server of its own with its data in data/db.json; an editor may not publish a post, a viewer may not change anything);',
    '`--add-users` makes the accounts administrator, editor and viewer, each @example.com with the workspace\'s shared password.',
    '`bash cmd-tools-react-admin-cli.sh <name>` says what the app is; `--npm <args>` runs npm in the app folder of the web container,',
    '`--build` builds and serves the admin again, `--restart` starts its server again, `--logs` shows its log,',
    '`--counts` says what the test app holds, `--add-users` and `--cancel-users` manage the default accounts.',
    '`bash cmd-tools-testing.sh <name>` sets up webship-js with the React Admin step pack; `--run` runs the suite.',
    `For React Admin work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Only the open-source framework and its own packages: never a paid module, a hosted service or a sign-in to any vendor.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
