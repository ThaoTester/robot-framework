*** Settings ***
Library    Browser
# Resource    ../keywords/web-common.robot

*** Keywords ***

Input By Placeholder
    [Arguments]    ${placeholder}
    ${locator}=    Set Variable    xpath=//input[contains(@placeholder, '${placeholder}')]
    RETURN    ${locator}

Select Radio Option By Label
    [Arguments]    ${label}
    ${locator}=    Set Variable    xpath=//label[text()='${label}']
    RETURN    ${locator}

Select Checkbox Option By Label
    [Arguments]    ${label}
    ${locator}=    Set Variable    xpath=//label[text()='${label}']
    RETURN    ${locator}

Get State Dropdown Locator
    ${locator}=    Set Variable    xpath=//div[@id='state']//*[contains(@class, 'css-1hwfws3')]
    RETURN    ${locator}

Get State Dropdown Option Locator
    [Arguments]    ${value}
    ${locator}=    Set Variable    xpath=//div[text()='${value}']
    RETURN    ${locator}

Get City Dropdown Locator
    ${locator}=    Set Variable    xpath=//div[@id='city']//*[contains(@class, 'css-1hwfws3')]
    RETURN    ${locator}

Get City Dropdown Option Locator
    [Arguments]    ${value}
    ${locator}=    Set Variable    xpath=//div[text()='${value}']
    RETURN    ${locator}

Get Current Address Locator
    ${locator}=    Set Variable    id=currentAddress
    RETURN    ${locator}

Get Date Of Birth Locator
    ${locator}=    Set Variable    id=dateOfBirthInput
    RETURN    ${locator}
