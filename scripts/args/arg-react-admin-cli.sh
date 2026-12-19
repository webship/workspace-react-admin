#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The React Admin project in this workspace.')
parser.add_argument('-n', '--npm',
                    default="_none_",
                    help='npm in the app folder of the web container, with its arguments. A value that starts with a dash is joined to the flag with =. Example: --npm "ls react-admin"')
parser.add_argument('-b', '--build',
                    action='store_true',
                    default=False,
                    help='Build the admin for production again (vite build) and serve the new build.')
parser.add_argument('-r', '--restart',
                    action='store_true',
                    default=False,
                    help='Start the app\'s server again.')
parser.add_argument('--logs',
                    action='store_true',
                    default=False,
                    help='Show the end of the web container\'s log.')
parser.add_argument('--counts',
                    action='store_true',
                    default=False,
                    help='Say what the test app holds (the accounts and the records of each resource), to compare test runs.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='Make the default accounts administrator, editor and viewer again (their passwords and roles back).')
parser.add_argument('-x', '--cancel-users',
                    action='store_true',
                    default=False,
                    help='Remove the default accounts from the app.')
ARGEOF
