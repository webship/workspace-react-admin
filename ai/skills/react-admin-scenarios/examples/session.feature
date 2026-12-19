@session
Feature: The session and the frame of the admin
  As a person who uses the admin
  I want to log in and out, and see only what my account may open
  So that the admin knows who I am and keeps the rest from me

  Scenario: A wrong password is refused on the login page
    Given I am an anonymous user
    When I go to the homepage
    Then I should not be logged in
    When I log in with the username "editor" and the password "wrong-password"
    Then I should see the error notification "Invalid username or password."
    And I should not be logged in

  Scenario: An account logs in with the login form and logs out again
    Given I am an anonymous user
    When I go to the homepage
    And I log in as "editor" with the login form
    Then I should be logged in as "editor"
    And I should see "Welcome to the Webship test admin"
    When I log out
    Then I should not be logged in

  Scenario: The menu offers what the account may open
    Given I am a logged in user with the "administrator" user
    Then the menu should offer "Posts"
    And the menu should offer "Authors"
    When I open "Authors" in the menu
    Then the app bar should show the title "Authors"
    And the list should show a row with "Ada Brook"

  Scenario: An account opens a page it may not open
    Given I am a logged in user with the "editor" user
    Then the menu should offer "Comments"
    But the menu should not offer "Authors"
    When I go to "/#/authors"
    Then I should see the access-denied page
