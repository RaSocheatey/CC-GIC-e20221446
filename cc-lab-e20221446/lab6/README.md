# Cloud Lab 6 Submission — S3 Events with AWS Lambda

- **Student name:** RA SOCHEATEY
- **Student ID:** e20221446
- **Learner Lab user name:** voclabs/user5717372=RA_SOCHEATEY_2
- **Bucket name:** my-bucket-717002727673
- **Date completed:** December 11, 2026

---

## Files sorted by type

![Uploaded file moved into its type folder](images/01-s3-organized.png)

Which files did you upload, and which folders did the function create?

I uploaded `BankCorpPenetrationReport.pdf`. The function created the `pdf/` folder and moved the file into it.

## CloudWatch logs

![CloudWatch log events](images/02-cloudwatch-logs.png)

## Function code

My function code is in [lambda_function.py](lambda_function.py).

---

## Questions

1. Describe, step by step, what happens from the moment you click **Upload** until the log line appears in CloudWatch. Name each AWS service involved.

   1. **Amazon S3** stores the uploaded file in my bucket and creates a PUT event.
   2. The S3 trigger sends the event, with the bucket name and file name, to **AWS Lambda**.
   3. Lambda runs my function using the permissions of the **AWS IAM** role `LabRole`.
   4. The function copies the file into its type folder in S3 and deletes the original.
   5. The function counts the files in each folder and prints the result.
   6. Lambda sends the printed line to **Amazon CloudWatch Logs**.

2. Why was the trigger limited to **PUT** events? What would happen with **All object create events**?

   The function writes to the same bucket that triggers it. My upload is a PUT event, but the function's `copy_object` is a Copy event, so it does not start the function again. With All object create events, the copy would start the function again. The second run would try to copy the file onto itself, S3 would refuse, and Lambda would retry. Code that writes a new key each time could loop endlessly.

3. The function uses `LabRole`. Which two permissions does this role need for the function to work?

   - Permission to use S3: list the bucket, and read, write and delete objects.
   - Permission to write to CloudWatch Logs: create log groups and streams, and add log events.

4. You never started or stopped a server in this lab. Who runs your code, and what do you pay for?

   AWS Lambda runs my code on servers that AWS manages. Lambda charges for the number of requests and for how long the code runs, based on the memory given to it. S3 storage and requests, and CloudWatch Logs, are billed separately.

## Problems and how I solved them (optional)

My first test runs failed with a `NoSuchKey` error on `CopyObject`. The likely cause was spaces or special characters in the file name. I uploaded a file with no spaces in its name, and the function worked.

## AI note (optional)

One suggestion an AI tool gave you and how you checked it.

An AI tool suggested that the `NoSuchKey` error came from the file name. I checked by uploading a file with a simple name and reading the CloudWatch log, which showed `We have 1 pdf file(s).`

## Clean up

- [ ] Lambda function deleted.
- [ ] S3 bucket emptied and deleted.