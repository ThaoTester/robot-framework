*** Settings ***
Library    Browser
Resource    ../variables/global.robot
Resource    ../locators/locators_common.robot

*** Keywords ***
Open Browser Session
    New Browser    ${BROWSER}    headless=${HEADLESS}
    New Context
    Set Browser Timeout    ${TIMEOUT}
    New Page

Go To Base
    [Arguments]    ${url}
    Go To    ${url}

Close Browser Session
    Sleep    3s
    Close Browser

I input ${value} in the ${placeholder} field
    ${locator}=    Input By Placeholder    ${placeholder}
    Wait For Elements State    ${locator}    visible
    Clear text    ${locator}
    Fill text    ${locator}    ${value}

I select ${value} in the ${name} radio
    ${locator}=    Select Radio Option By Label    ${value}
    Wait For Elements State    ${locator}    visible
    Click    ${locator}

I select ${value} in the ${name} checkbox
    ${locator}=    Select Checkbox Option By Label    ${value}
    Wait For Elements State    ${locator}    visible
    Click    ${locator}

I select ${value} in the State dropdown
    ${dropdown}=    Get State Dropdown Locator
    Click    ${dropdown}

    ${option}=    Get State Dropdown Option Locator    ${value}
    Click    ${option}

I select ${value} in the City dropdown
    ${dropdown}=    Get City Dropdown Locator
    Click    ${dropdown}

    ${option}=    Get City Dropdown Option Locator    ${value}
    Click    ${option}

I input ${value} in the Current Address field
    ${locator}=    Get Current Address Locator
    Wait For Elements State    ${locator}    visible
    Fill Text    ${locator}    ${value}

I input ${value} in the Date of Birth field
    ${locator}=    Get Date Of Birth Locator
    Click    ${locator}
    Wait For Elements State    ${locator}    visible
    Clear Text    ${locator}
    Fill Text     ${locator}    ${value}
    Press Keys    ${locator}    ENTER


