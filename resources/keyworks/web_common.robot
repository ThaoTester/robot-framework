*** Settings ***
Library    Browser
Resource    ../../variables/global.robot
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

I select ${option} in the ${label} dropdown
    [Documentation]    Chọn option trong React Select dropdown
    ${dropdown_locator}=    React Select By Label    ${label}
    Scroll To Element    ${dropdown_locator}
    Wait For Elements State    ${dropdown_locator}    visible
    Click    ${dropdown_locator}
    ${option_locator}=    React Select Option    ${option}
    Wait For Elements State    ${option_locator}    visible
    Click    ${option_locator}
    Keyboard Key    press    Escape

I select ${option} in the native select ${select_id}
    [Documentation]    Chọn option trong native HTML select
    ${locator}=    Native Select By Id    ${select_id}
    Wait For Elements State    ${locator}    visible
    Select Options By    ${locator}    text    ${option}

I select options in the ${label} multiselect dropdown
    [Documentation]    Chọn nhiều options trong React Select multiselect dropdown
    [Arguments]    @{options}
    ${dropdown_locator}=    React Multiselect By Label    ${label}
    ${input_locator}=    React Multiselect Input By Label    ${label}
    Scroll To Element    ${dropdown_locator}
    Wait For Elements State    ${dropdown_locator}    visible
    FOR    ${option}    IN    @{options}
        Focus    ${input_locator}
        Keyboard Key    press    ArrowDown
        ${option_locator}=    React Select Option    ${option}
        Wait For Elements State    ${option_locator}    visible
        Click    ${option_locator}
    END
    Keyboard Key    press    Escape

I select options in the native multiselect ${select_id}
    [Documentation]    Chọn nhiều options trong native HTML multiselect
    [Arguments]    @{options}
    ${locator}=    Native Select By Id    ${select_id}
    Scroll To Element    ${locator}
    Wait For Elements State    ${locator}    visible
    Select Options By    ${locator}    text    @{options}
