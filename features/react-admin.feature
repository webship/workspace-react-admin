Feature: The React Admin plugin on the dashboard
  Once the plugin is activated and installed, the sites folders offer the React Admin builder, each
  AI folder lists the items of its kind the plugin ships, and the Plugins page lists the plugin
  with its steps.

  # Settings lists every plugin that was added; the package and what the plugin ships are on its own page.
  Scenario: Settings lists the plugin, and its own page names its package and what it ships
    Given I am on "/settings"
     Then I should see "React Admin"
     When I go to "/settings/plugin/react-admin"
     Then I should see "@webship.co/workspace-react-admin"
      And I should see "cmd-react-admin-project.sh"
      And I should see "react-admin-site-builder"

  Scenario: A sites folder offers the React Admin builder
    Given I am on "/dev"
     Then "option[value='cmd-react-admin-project.sh']" should be attached

  # The AI folders are searched by name: with every plugin on, a folder lists more than one page of items.
  Scenario: The AI Agents folder lists the agents the plugin ships
    Given I am on "/ai-agents?q=react-admin-"
     Then I should see "react-admin-site-builder"
      And I should see "react-admin-tester"

  Scenario: The AI Skills folder lists the skill the plugin ships
    Given I am on "/ai-skills?q=react-admin-scenarios"
     Then I should see "react-admin-scenarios"

  Scenario: The AI Commands folder lists the command the plugin ships
    Given I am on "/ai-commands?q=react-admin-test"
     Then I should see "react-admin-test"

  Scenario: The AI Prompts folder lists the prompts the plugin ships
    Given I am on "/ai-prompts?q=react-admin-"
     Then I should see "react-admin-build-and-test"
      And I should see "react-admin-scenarios-for-an-area"
