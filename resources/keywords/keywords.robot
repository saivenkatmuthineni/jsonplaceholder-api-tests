*** Settings ***
Library     Collections
Resource    common.resource

*** Keywords ***
Get Post By Id
    [Documentation]    Retrieves a single post by its id.
    [Arguments]    ${post_id}    ${expected_status}
    ${response}=    Execute API Request    RequestType=GET    endpoint=/posts/${post_id}   statuscode=${expected_status}
    RETURN    ${response}

Validate Post Schema
    [Documentation]    Asserts that a post dictionary contains the expected keys with the expected value types. Centralizes schema checks so every test suite validates posts the same way.
    [Arguments]    ${post}
    Dictionary Should Contain Key    ${post}    id
    Dictionary Should Contain Key    ${post}    userId
    Dictionary Should Contain Key    ${post}    title
    Dictionary Should Contain Key    ${post}    body
    Should Be True    isinstance($post['id'], int)    msg=id should be an integer
    Should Be True    isinstance($post['userId'], int)    msg=userId should be an integer
    Should Be True    isinstance($post['title'], str)    msg=title should be a string
    Should Be True    isinstance($post['body'], str)    msg=body should be a string

Validate Post Response
    [Documentation]    Fully validates a single-post API response so test cases
    ...    never need to write assertions inline: checks the status code,
    ...    validates the post schema, and (optionally) that the returned
    ...    post's id/title/body/userId match what was expected. Returns the
    ...    parsed post so the caller can log or reuse it.
    [Arguments]    ${response}    ${expected_status}    ${expected_id}=${NONE}
    ...    ${expected_title}=${NONE}    ${expected_body}=${NONE}    ${expected_userId}=${NONE}
    Should Be Equal As Integers    ${response.status_code}    ${expected_status}
    ...    msg=Expected status ${expected_status} but got ${response.status_code}. Body: ${response.text}
    ${post}=    Set Variable    ${response.json()}
    Validate Post Schema    ${post}
    IF    $expected_id is not None
        Should Be Equal As Integers    ${post}[id]    ${expected_id}
        ...    msg=Expected post id ${expected_id} but got ${post}[id]
    END
    IF    $expected_title is not None
        Should Be Equal As Strings    ${post}[title]    ${expected_title}
        ...    msg=Expected title '${expected_title}' but got '${post}[title]'
    END
    IF    $expected_body is not None
        Should Be Equal As Strings    ${post}[body]    ${expected_body}
        ...    msg=Expected body '${expected_body}' but got '${post}[body]'
    END
    IF    $expected_userId is not None
        Should Be Equal As Integers    ${post}[userId]    ${expected_userId}
        ...    msg=Expected userId ${expected_userId} but got ${post}[userId]
    END
    RETURN    ${post}

Create Post Payload
    [Documentation]    Builds a post payload dictionary from individual fields.
    [Arguments]    ${title}    ${body}    ${userId}    ${id}=${NONE}
    IF    $id is not None
        ${payload}=    Create Dictionary    id=${id}    title=${title}    body=${body}    userId=${userId}
    ELSE
        ${payload}=    Create Dictionary    title=${title}    body=${body}    userId=${userId}
    END
    RETURN    ${payload}

Create Post
    [Documentation]    Creates a new post.
    [Arguments]    ${payload}    ${expected_status}
    ${response}=    Execute API Request    RequestType=POST    endpoint=/posts
    ...    payload=${payload}    statuscode=${expected_status}
    RETURN    ${response}

Update Post
    [Documentation]    Fully updates an existing post (PUT).
    [Arguments]    ${post_id}    ${payload}    ${expected_status}
    ${response}=    Execute API Request    RequestType=PUT    endpoint=/posts/${post_id}
    ...    payload=${payload}    statuscode=${expected_status}
    RETURN    ${response}

Validate Not Found Response
    [Documentation]    Validates a "resource not found" API response.
    [Arguments]    ${response}    ${expected_status}
    Should Be Equal As Integers    ${response.status_code}    ${expected_status}
    ...    msg=Expected status ${expected_status} but got ${response.status_code}. Body: ${response.text}
    Should Not Contain    ${response.text}    userId
    ...    msg=Response unexpectedly contained post data for a non-existing id
