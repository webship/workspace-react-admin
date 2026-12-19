---
name: react-admin-scenarios
description: Write webship-js scenarios for an admin of the React Admin framework in the Webship Workspace from phrases that exist — the React Admin step pack's steps by area (the login page and who is logged in, the menu and the frame with its access-denied and not-found pages, the theme and the language, lists with their search, filters, sort, pagination, selection and bulk actions, forms with their field errors, tabs, select and autocomplete inputs and repeated fields, the fields of a record's page, notifications with "Undo", the confirmation dialog), the handles of the users registry, the traps found on a real admin, and three features that pass on an admin built with the test app and the default accounts. Use when writing or fixing a scenario for a React Admin app, choosing a step for a list, a form or a change, or turning a manual check of a role into a feature.
---

# react-admin-scenarios

Scenarios for an admin built with the React Admin plugin (`bash cmd-react-admin-project.sh <site> --install
--add-users`, the skeleton of the framework's tool with the test app of the step pack, built for production) in a
container-based workspace (DDEV by default), tested with webship-js and `@webship-js/react-admin-steps` once
`bash cmd-tools-testing.sh <site>` set the project up. Every phrase below exists in the pack or in webship-js; a
scenario names no platform.

## The accounts

Log in by a handle of the users registry in `cucumber.js`: `administrator` (changes everything, publishes posts, sees
the authors), `editor` (changes posts and comments, may not publish a post) and `viewer` (reads). Never write a
password; never create or delete an account in a suite.

## The session and the frame

```gherkin
Given I am a logged in user with the "editor" user
Given I am an anonymous user
When I go to the homepage
When I log in as "viewer" with the login form
When I log in with the username "viewer" and the password "wrong-password"
Then I should see the error notification "Invalid username or password."
Then I should be logged in as "editor"
Then I should not be logged in
When I log out
When I open "Posts" in the menu
Then the menu should not offer "Authors"
Then the app bar should show the title "Posts"
Then I should see the access-denied page
Then I should see the not-found page
When I switch to the dark theme
Then the admin should use the dark theme
When I choose the language "Français"
Then the admin should be in "Français"
When I wait for the data to load
When I refresh the data
```

## Lists

```gherkin
Then the list should show 10 rows
Then the list should show a row with "Walking the old town"
Then the row "Walking the old town" should show "published" in the "Status" column
When I search the list for "garden"
When I add the filter "Status"
When I set the filter "Status" to "Draft"
When I remove the filter "Status"
When I sort the list by "Title"
Then the list should be sorted by "Title" in ascending order
Then the pagination should read "1-10 of 13"
When I go to page 2 of the list
When I open the row "Walking the old town"
When I click "Edit" in the row "Walking the old town"
When I select the rows "Planning a weekend trip", "Notes on a rainy afternoon"
Then 2 rows should be selected
When I apply the bulk action "Publish"
```

## Forms and records

```gherkin
When I enter "Webship test post" in the "Title" field
When I choose "Ben Carter" in the "Author" field
When I open the form tab "Body"
Then the form tab "Body" should show an error
Then the "Author" field should show the error "Required"
Then the "Title" field should not show an error
When I add an item to "Tags"
When I remove item 1 of "Tags"
Then "Tags" should have 0 items
Then the form should not be ready to save
When I save the form
Then the "Author" field should read "Chloe Dunn"
```

## Notifications and confirmations

```gherkin
Then I should see the notification "Element created"
Then I should see the error notification "Only an administrator may publish a post."
Then the change should be waiting for the server
When I undo the change
When I wait for the change to reach the server
Then I should not see a notification
Then I should see the confirmation "Delete comment"
When I cancel the dialog
When I confirm the dialog
```

## Traps found on a real admin

- A change of a record and a bulk action show at once, with "Undo" in their notification, and reach the server only
  when the notification closes: `I wait for the change to reach the server` before you read what stayed. A refusal of
  the server then shows as an error notification and the list goes back.
- A delete that asks first (a comment) has no "Undo": confirm the dialog, and the server answers before the list
  changes.
- The label of a required field ends with "*": type with `I enter "…" in the "Title" field`, which reads the label as
  a person does (webship-js's `I fill in "Title" with "…"` looks for the label with the "*").
- The "Save" button is off until a field changes; a field on another tab is still checked, and its tab is marked.
- The list keeps its filters, sort and page in the address, and in the admin's store until the account logs out.
- The labels of the app bar's buttons change with the language: the pack finds them by their place, not their label.
- A scenario about a refusal of the server carries `@js-off`: the browser logs "Failed to load resource" for it.

## Examples

- [`examples/session.feature`](examples/session.feature): a wrong password, logging in and out, the menu by role, the access-denied page.
- [`examples/lists.feature`](examples/lists.feature): pagination, a search, a filter added, set and removed, the sort.
- [`examples/changes.feature`](examples/changes.feature): a record made with every kind of field and deleted, a change the server refuses, a delete that asks first.

Copy them into `tests/features/` of a project of an admin built with `--install --add-users` and run them:

```bash
bash cmd-tools-testing.sh <site> --run --path tests/features/session.feature
```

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
- **For React Admin.** Start with `ch07-waiting-dynamic-content.md` (waiting on the app's own signals, never on the clock),
  `ch10-authentication-authorization.md` (logins, refusals and what each role may do) and
  `ch06-form-testing-recipes.md` (the fields, messages and buttons of a form).
