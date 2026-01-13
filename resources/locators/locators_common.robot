*** Settings ***
Library    Browser
# Resource    ../keywords/web-common.robot

*** Keywords ***

React Select By Label
    [Documentation]    Trả về locator cho React Select dropdown dựa trên label text
    [Arguments]    ${label}
    ${locator}=    Set Variable    xpath=//*[contains(text(),'${label}')]/following::*[contains(@class,'-control')][1]
    RETURN    ${locator}

React Select Option
    [Documentation]    Trả về locator cho option trong React Select dropdown
    [Arguments]    ${option_text}
    ${locator}=    Set Variable    xpath=//*[contains(@class,'-option')][contains(.,'${option_text}')]
    RETURN    ${locator}

Native Select By Id
    [Documentation]    Trả về locator cho native HTML select element
    [Arguments]    ${select_id}
    ${locator}=    Set Variable    id=${select_id}
    RETURN    ${locator}

React Multiselect By Label
    [Documentation]    Trả về locator cho React Select multiselect dựa trên label text
    [Arguments]    ${label}
    ${locator}=    Set Variable    xpath=//*[contains(text(),'${label}')]/following::*[contains(@class,'-control')][1]
    RETURN    ${locator}

React Multiselect Input By Label
    [Documentation]    Trả về locator cho input của React Select multiselect
    [Arguments]    ${label}
    ${locator}=    Set Variable    xpath=//*[contains(text(),'${label}')]/following::input[1]
    RETURN    ${locator}