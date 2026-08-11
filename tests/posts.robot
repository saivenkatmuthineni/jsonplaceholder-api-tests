*** Settings ***
Documentation    Test suite for the /posts resource - GET, POST, PUT and a
...    negative-path scenario.
Resource         ../resources/keywords/common.resource
Resource         ../resources/keywords/keywords.robot
Variables        ../testdata/posts.yaml
Suite Setup      Create API Session
Suite Teardown   Delete API Session
Test Tags        regression    posts

*** Test Cases ***
Get Post By Valid Id Returns Matching Post
    [Documentation]    GET /posts/{id} should return the post with a matching id.
    [Tags]    smoke
    ${response}=    Get Post By Id    post_id=${GET_POST.valid_id}    expected_status=${GET_POST.valid_id_expected_status}
    Validate Post Response    ${response}    expected_status=${GET_POST.valid_id_expected_status}    expected_id=${GET_POST.valid_id}

Create Post With Valid Payload Returns Created Post
    [Documentation]    POST /posts with a valid payload should return the
    ...    created post, echoing back submitted fields plus a generated id.
    [Tags]    smoke
    ${payload}=    Create Post Payload    title=${CREATE_POST.title}    body=${CREATE_POST.body}    userId=${CREATE_POST.userId}
    ${response}=    Create Post    payload=${payload}    expected_status=${CREATE_POST.expected_status}
    Validate Post Response    ${response}    expected_status=${CREATE_POST.expected_status}    expected_title=${CREATE_POST.title}
    ...    expected_body=${CREATE_POST.body}    expected_userId=${CREATE_POST.userId}

Update Post With Valid Payload Returns Updated Post
    [Documentation]    PUT /posts/{id} with a valid payload should return the
    ...    post reflecting the updated fields.
    [Tags]    smoke
    ${payload}=    Create Post Payload    id=${UPDATE_POST.id}    title=${UPDATE_POST.title}    body=${UPDATE_POST.body}    userId=${UPDATE_POST.userId}
    ${response}=    Update Post    post_id=${UPDATE_POST.id}    payload=${payload}    expected_status=${UPDATE_POST.expected_status}
    Validate Post Response    ${response}    expected_status=${UPDATE_POST.expected_status}    expected_id=${UPDATE_POST.id}
    ...    expected_title=${UPDATE_POST.title}    expected_body=${UPDATE_POST.body}

Get Post With Invalid Id Returns 404
    [Documentation]    GET /posts/{id} for a non-existing id should return 404
    ...    with no post data, not a 200 with a fabricated resource.
    [Tags]    negative
    ${response}=    Get Post By Id    post_id=${GET_POST.invalid_id}    expected_status=${GET_POST.invalid_id_expected_status}
    Validate Not Found Response    ${response}    expected_status=${GET_POST.invalid_id_expected_status}
