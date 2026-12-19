#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Add the test app of the step pack to the skeleton (posts, comments and authors, a session with roles, two languages, the dark theme, and a small REST server of its own with its data). Without it the skeleton as it comes, built and served.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='With --install, make the default accounts administrator, editor and viewer (each its own role, @example.com, the workspace\'s shared password). What the test scenarios log in as.')
parser.add_argument('-v', '--admin-version',
                    default="",
                    help='The release of the framework and its tool, 5.15.9 (the current one) by default. Example: --admin-version 5.15.9')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the app in a browser when it is ready.')
ARGEOF
