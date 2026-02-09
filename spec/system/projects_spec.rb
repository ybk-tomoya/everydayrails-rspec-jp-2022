require 'rails_helper'

RSpec.describe "Projects", type: :system do
  scenario "user creates a new project" do
    user = FactoryBot.create(:user)
    # using our custom login helper:
    # sign_in_as user
    # or the one provided by Devise:
    sign_in user

    visit root_path

    expect {
      click_link "New Project"
      fill_in "Name", with: "Test Project"
      fill_in "Description", with: "Trying out Capybara"
      click_button "Create Project"

      aggregate_failures do
        expect(page).to have_content "Project was successfully created"
        expect(page).to have_content "Test Project"
        expect(page).to have_content "Owner: #{user.name}"
      end
    }.to change(user.projects, :count).by(1)
  end

  scenario "user completes a project" do
    user = FactoryBot.create(:user)
    project = FactoryBot.create(:project, owner: user)
    login_as user, scope: :user

    visit project_path(project)

    expect(page).to_not have_content "Completed"

    click_button "Complete"

    # save_and_open_page
    expect(project.reload.completed?).to be true
    expect(page).to have_content "Congratulations, this project is complete."
    expect(page).to have_content "Completed"
    expect(page).to_not have_button "Complete"
  end

  scenario "dashboard hides completed projects" do
    user = FactoryBot.create(:user)
    visible = FactoryBot.create(:project, name: "Visible Project", owner: user, completed: false)
    hidden = FactoryBot.create(:project, name: "Hidden Project", owner: user, completed: true)
    
    sign_in user
    visit root_path
    expect(page).to have_content "Visible Project"
    expect(page).to_not have_content "Hidden Project"
  end
end
