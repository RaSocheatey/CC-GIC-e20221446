# Cloud Lab 5 Submission — AWS Database Lab

- **Student name:** Ra Socheatey
- **Student ID:** e20221446
- **Learner Lab user name:** voclabs/user5717372=RA_SOCHEATEY_2
- **Date completed:** 2026-11-26

Make sure resource names, statuses and endpoints are readable in every screenshot. Never show your database passwords or the AWS access key, secret key or session token.

---

## 1. Security Group Rules

`aws-database-options-security-group` with its inbound rules (SSH port 22, Custom TCP ports 8000 and 5173) and its outbound rule.

![Security group rules](images/01-security-group.png)

## 2. EC2 Instance Running

`aws-database-options-lab-instance` in the **Running** state with `aws-database-options-security-group` attached.

![EC2 instance running](images/02-ec2-running.png)

## 3. S3 Bucket

Your `clab-imagestore-…` bucket with its public access settings and bucket policy visible.

![S3 bucket permissions](images/03-s3-bucket.png)

## 4. RDS DB Instance

`aws-dbo-sql` with the status **Available** and its endpoint visible.

![RDS DB instance](images/04-rds-sql.png)

## 5. Aurora DB Status

The `aws-dbo-aurora` cluster with the status **Available** and its writer and reader endpoints visible.

![Aurora DB status](images/05-aurora-cluster.png)

## 6. DynamoDB Table

The `posts` table with the status **Active** and its partition key `post_id` visible.

![DynamoDB table](images/06-dynamodb-table.png)

## 7. Application Configuration and Testing

The EC2 instance terminal after `npm start`, showing that the application started.

![Application started in the terminal](images/07-app-start.png)

The application running in your browser at `http://<Public_IP_of_EC2>:5173`, with the address bar visible.

![Application in the browser](images/08-app-browser.png)

## 8. Final Infrastructure

One collage of the resources you created: EC2 instance, security group, RDS and Aurora databases, DynamoDB table and S3 bucket.

![Final infrastructure](images/09-final-infrastructure.png)

## Signup and Sample Post (optional)

The signup or login page and a sample post.

![Signup and sample post](images/10-signup-post.png)

## Errors and troubleshooting (optional)

| Error | Cause | What I did |
|---|---|---|
| `ERROR 1045 (28000): Access denied for user 'admin'` when connecting to RDS with `mysql` | Password mistyped | Ran the `mysql` command again and typed the password carefully; the connection worked. |
| The RDS "Create database" form defaulted to the Production template (`db.m7g.large`, 400 GiB io2, Secrets Manager, Enhanced Monitoring) | Default settings not allowed in the Learner Lab | Chose Dev/Test first, then Single-AZ, `db.t4g.small`, gp2 20 GiB, Self managed password, and unticked Enhanced Monitoring, encryption and deletion protection. |
| The original `backend.py` on the server had no `SESSION_TOKEN` | Learner Lab credentials are temporary and need a session token | Added `SESSION_TOKEN` and passed `aws_session_token` to the boto3 session and the S3 client. |
| "Sign up failed" in the browser | The Aurora password in `backend.py` did not match the cluster's password. A test connection returned `1045 Access denied` for Aurora while RDS was OK. | Set `AURORA_PASSWORD` to the correct password, restarted the app with `npm start`, then signup, login and posting worked. |
| Some security groups (`ec2-rds-*`, `rds-ec2-*`) were not deleted during cleanup | They reference each other in their rules | Deleted the rules first, then the groups. Security groups have no cost. |

---

## Questions

1. **Signup writes to the Aurora writer endpoint and login reads from the reader endpoint. Your cluster has no Aurora Replica. Which instance answers the reader endpoint, and why does the application still work?**

   With no Aurora Replica, the reader endpoint points to the only instance in the cluster, `aws-dbo-aurora-instance-1`, which is the writer. Both endpoints reach the same database, so a user saved through the writer endpoint is found right away through the reader endpoint. If a replica is added later, reads would move to it without any code change.

2. **A post is split between the `user_post` table in RDS and the `posts` table in DynamoDB. What does each one store, and how does `/get_posts` join them?**

   RDS `user_post` stores the post `id` and the `username` of its author: it records who posted what. DynamoDB `posts` stores the post itself: `post_id`, `title`, `content` and the optional `media` URL of the image in S3. `/get_posts` first reads all rows from `user_post`, then calls `get_item` in DynamoDB with each `id` as the `post_id`, and adds the `username` to the item. The join is done in the Python code, not by a database.

3. **The post ID is the username followed by the time (`%H:%M:%S`). What happens if the same user publishes two posts in the same second, or on two different days at the same time?**

   Both cases produce the same ID, because the ID has no date and no sub-second part. The `INSERT` into `user_post` fails with a duplicate primary key error, so the API returns "Error creating Post" and the second post is lost. Nothing is written to S3 or DynamoDB because the RDS insert runs first. Adding the date and a random part (for example a UUID) to the ID would fix it.

4. **Why does the post content go into DynamoDB instead of a SQL table, according to the lab's database design?**

   Posts do not all have the same fields: some have an image (`media`) and some do not. DynamoDB is a NoSQL store with no fixed schema, so each item stores only the attributes it has, while a SQL table needs every column defined in advance.

5. **The `users` table stores the password exactly as the user typed it, and the S3 bucket allows anyone to read its objects. Name one risk of each choice.**

   - **Plain-text passwords:** anyone who can read the database, a backup or a log can see every user's password. Users often reuse passwords, so a leak also exposes their other accounts. The backend even prints the signup data, including the password, in the terminal. Passwords should be stored as salted hashes (for example bcrypt).
   - **Public bucket:** anyone with an object URL can view or download it, and the keys are easy to guess (`posts/<username><time>/<file>`), so all images can be scraped, including private ones. Short-lived pre-signed URLs with a private bucket would be safer.

## Clean up

- [x] EC2 instance terminated and `aws-database-options-security-group` deleted.
- [x] RDS instance `aws-dbo-sql` and Aurora cluster `aws-dbo-aurora` deleted.
- [x] S3 bucket emptied and deleted.
- [x] DynamoDB table `posts` deleted.