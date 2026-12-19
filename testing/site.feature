Feature: The admin answers, its accounts log in, and a list and a change work
  As the owner of the admin
  I want the login, each default account, a list and a change to work
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # The accounts are the default ones (cmd-tools-react-admin-cli.sh --add-users); a scenario logs in by a handle of the
  # users registry in cucumber.js, so no password is written here. It passes on an admin built with --install
  # --add-users (the test app of the step pack, a production build).

  @critical
  Scenario: The admin answers with its login page
    Given I am an anonymous user
    When I go to the homepage
    Then I should not be logged in

  Scenario: An editor logs in through the login form and out again
    Given I am an anonymous user
    And I go to the homepage
    When I log in as "editor" with the login form
    Then I should be logged in as "editor"
    When I log out
    Then I should not be logged in

  Scenario Outline: Each default account logs in
    Given I am a logged in user with the "<user>" user
    Then I should be logged in as "<user>"
    And the menu should offer "Posts"

    Examples:
      | user          |
      | administrator |
      | editor        |
      | viewer        |

  Scenario: Only an administrator sees the authors
    Given I am a logged in user with the "administrator" user
    Then the menu should offer "Authors"
    Given I am a logged in user with the "editor" user
    Then the menu should not offer "Authors"

  @js-off
  Scenario: A wrong password is refused
    Given I am an anonymous user
    When I go to the homepage
    And I log in with the username "viewer" and the password "not-the-right-one"
    Then I should see the error notification "Invalid username or password."
    And I should not be logged in

  Scenario: The list of posts answers, with its pagination and its search
    Given I am a logged in user with the "viewer" user
    When I open "Posts" in the menu
    Then the list should show 10 rows
    And the pagination should read "1-10 of 13"
    When I search the list for "garden"
    Then the list should show a row with "Getting started with the garden"

  Scenario: A post made, then deleted
    Given I am a logged in user with the "editor" user
    When I go to "/#/posts/create"
    And I wait for the data to load
    And I enter "Webship test site post" in the "Title" field
    And I choose "Ada Brook" in the "Author" field
    And I open the form tab "Body"
    And I enter "A post of the first feature." in the "Body" field
    And I save the form
    Then I should see the notification "Element created"
    When I open "Posts" in the menu
    And I search the list for "Webship test site post"
    And I select the row "Webship test site post"
    And I apply the bulk action "Delete"
    And I wait for the change to reach the server
    And I refresh the data
    Then the list should show 0 rows
