*** Settings ***
Resource    ../variables/env/dev.robot
Resource    ../variables/global.robot
Resource    ../resources/keyworks/web_common.robot

Suite Setup    Open Browser To Site
Suite Teardown    Close Browser Session


*** Keywords ***
Open Browser To Site
    Open Browser Session
    Go To Base    ${BASE_URL}

*** Test cases ***
Practice Form
    Go To Base    ${BASE_URL}

Select Menu Test
    Go To Base    ${BASE_URL}
    # React Select dropdown
    I select Group 1, option 1 in the Select Value dropdown
    I select Dr. in the Select One dropdown
    # Native HTML select
    I select Blue in the native select oldSelectMenu
    # React Multiselect dropdown
    I select options in the Multiselect drop down multiselect dropdown    Green    Blue
    # Native HTML multiselect
    I select options in the native multiselect cars    Volvo    Audi