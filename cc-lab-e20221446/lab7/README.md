# Lab 7 — Developing RESTful Microservices with API Gateway and DynamoDB

| Item         | Details                                                      |
| ------------ | ------------------------------------------------------------ |
| Student      | RA SOCHEATEY                                                 |
| Student ID   | e20221446                                                    |
| Work         | Individual, AWS Academy Learner Lab                          |
| Region       | US East (N. Virginia) `us-east-1`                            |
| Technologies | Amazon API Gateway, Amazon DynamoDB, AWS IAM, AWS CloudShell |

## Overview

In this lab I built a REST API with Amazon API Gateway that is integrated **directly** with an Amazon DynamoDB table, with no server and no Lambda function in between. API Gateway translates each HTTP request into a DynamoDB API call using mapping templates, and uses the `LabRole` IAM role to get permission to call DynamoDB.

The API exposes two endpoints:

| Method | Path                      | DynamoDB action | Purpose                                   |
| ------ | ------------------------- | --------------- | ----------------------------------------- |
| `POST` | `/fruit`                  | `PutItem`       | Add a new fruit record from the JSON body |
| `GET`  | `/fruit/{name}?color=...` | `GetItem`       | Fetch one fruit by its name and color     |

```
Client (Python requests) ──► API Gateway (FruitsAPI, stage v1) ──► DynamoDB (Fruits)
                                   │ mapping templates
                                   └─ execution role: LabRole
```

## Part A — The Database

### Task 1 — DynamoDB table

I created the table **Fruits** with partition key `Name` (String) and sort key `Color` (String). `Flavor` is not part of the key, so it was not declared when creating the table; it is added with each item.

![Fruits table](images/01-dynamodb-table.png)

I populated the table from AWS CloudShell with [`populate_table.py`](populate_table.py), which uses boto3's `put_item` to insert three items. Two items share the name `Apple` but have different colors; because the primary key is `Name` + `Color`, they are separate items.

![Table items](images/02-dynamodb-items.png)

## Part B — The REST API

### Task 2 — REST API and resources

I created a Regional REST API named **FruitsAPI** with the resources `/fruit` and `/fruit/{name}`. The curly braces make `name` a path parameter.

![API resources](images/03-api-resources.png)

### Task 3 — GET method

- Integration type: AWS service, DynamoDB, HTTP method `POST`, action `GetItem`, execution role `LabRole`.
- Method request: required URL query string parameter `color`.
- Integration request: path parameter `name` mapped from `method.request.path.name`, and query string `color` mapped from `method.request.querystring.color`.

Mapping template (`application/json`):

```json
{
  "TableName": "Fruits",
  "Key": {
    "Name": {
      "S": "$input.params('name')"
    },
    "Color": {
      "S": "$input.params('color')"
    }
  }
}
```

`$input.params()` reads a request parameter, so `$input.params('name')` is the path parameter and `$input.params('color')` is the query string parameter. Together they form the full primary key that `GetItem` needs.

![GET mapping template](images/04-get-mapping-template.png)

### Task 4 — POST method

- Integration type: AWS service, DynamoDB, HTTP method `POST`, action `PutItem`, execution role `LabRole`.
- Model **AddFruit** (`application/json`) describes the request body: an object with string properties `name`, `color` and `flavor`. It is attached to the method request body.

Model schema:

```json
{
  "$schema": "http://json-schema.org/draft-04/schema#",
  "title": "AddFruitModel",
  "type": "object",
  "properties": {
    "name": { "type": "string" },
    "color": { "type": "string" },
    "flavor": { "type": "string" }
  }
}
```

Mapping template (`application/json`):

```
#set($inputRoot = $input.path('$'))
{
    "TableName": "Fruits",
    "Item": {
        "Name": {"S": "$inputRoot.name"},
        "Color": {"S": "$inputRoot.color"},
        "Flavor": {"S": "$inputRoot.flavor"}
    }
}
```

`$input.path('$')` returns the whole request body as JSON; the template stores it in `$inputRoot` and builds the DynamoDB item from its properties.

## Part C — Deploy and Test

### Task 5 — Deployment

I deployed the API to a new stage **v1**.

Invoke URL: `https://nqezg3xtae.execute-api.us-east-1.amazonaws.com/v1`

![Stage v1](images/07-stage.png)

### Task 6 — Invoking the API

**GET** — [`get_fruit.py`](get_fruit.py) calls `GET /fruit/Apple?color=Red`. The API returns the item exactly as stored in DynamoDB:

```json
{
  "Item": {
    "Flavor": { "S": "Sweet" },
    "Name": { "S": "Apple" },
    "Color": { "S": "Red" }
  }
}
```

![GET request](images/06-get-request.png)

**POST** — [`add_fruit.py`](add_fruit.py) sends `POST /fruit` with the body `{"name": "Grapes", "color": "Green", "flavor": "Sour"}`, then calls `GET /fruit/Grapes?color=Green` to confirm it was stored. `PutItem` returns an empty object `{}` on success, and the follow-up GET returns the new item:

```json
{}
{
    "Item": {
        "Flavor": { "S": "Sour" },
        "Name": { "S": "Grapes" },
        "Color": { "S": "Green" }
    }
}
```

![POST request](images/05-post-request.png)

## Clean Up

After taking all screenshots, I deleted the resources in reverse order of creation: first the **FruitsAPI** REST API, then the **Fruits** DynamoDB table.

## Security Note

No access key, secret key or session token appears in any script. The scripts ran in AWS CloudShell, which provides the Learner Lab credentials automatically, and boto3 picks them up without them being written in code.

## Conclusion

API Gateway can act as a full backend for simple CRUD operations by integrating directly with DynamoDB. Mapping templates convert the client's request (path parameters, query strings and JSON body) into the exact payload each DynamoDB action expects, so no Lambda function or server is needed. The trade-off is that responses come back in DynamoDB's raw format (with type descriptors such as `"S"`), which could be cleaned up with an integration response mapping template.
