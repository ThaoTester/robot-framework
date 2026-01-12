*** Settings ***
Resource    ../../variables/env/dev.robot
Resource    ../../variables/global.robot
Resource    ../../resources/keywords/web_common.robot

Suite Setup    Open Browser To Site
Suite Teardown    Close Browser Session


*** Keywords ***
Open Browser To Site
    Open Browser Session
    Go To Base    ${BASE_URL}

*** Test cases ***
Practice Form
    Go To Base    ${BASE_URL}
    I input Thao in the First Name field
    I input Nguyen in the Last Name field
    I input nmphthao@gmail.com in the name@example.com field
    I input 1234567890 in the Mobile Number field
    I select Female in the gender radio
    I select Sports in the Hobbies checkbox
    I select Music in the Hobbies checkbox   
    I select NCR in the State dropdown 
    I select Gurgaon in the City dropdown
    I input 123 Main Street in the Current Address field
    # I input 01 Jan 2000 in the Date of Birth field


