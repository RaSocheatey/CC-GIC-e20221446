# Cloud Lab 8 Submission — Cost Estimation

**Student name:** RA SOCHEATEY
**Student ID:** e20221446
**Date completed:** December 16, 2026
**Public estimate link:** PASTE_YOUR_LINK_HERE
**CSV export:** [estimate.csv](estimate.csv)

## 1. Services added

[My Estimate with three services](images/01-services-added.png)

## 2. Load balancer configuration

[Elastic Load Balancing configuration](images/02-load-balancer.png)

## 3. EC2 configuration

[EC2 configuration](images/03-ec2.png)

## 4. Cost summary

[Estimate summary](images/04-summary.png)

| Service                | Monthly cost (USD) | 12-month cost (USD) |
| ---------------------- | ------------------ | ------------------- |
| Elastic Load Balancing | 51.47              | 617.64              |
| Amazon EC2             | 32.19              | 386.31              |
| Amazon RDS for MySQL   | 285.07             | 3,420.84            |
| **Total**              | **368.73**         | **4,424.76**        |

## 5. CSV export

[CSV export](images/05-csv-export.png)

## 6. Shared link

[Share dialog](images/06-share-link.png)

## Questions

**1. Which service costs the most in your estimate? Give one reason from its configuration.**

Amazon RDS for MySQL costs the most, at 285.07 USD per month, which is about 77% of the total. It uses the Multi-AZ deployment, so AWS runs a second standby database instance in another Availability Zone, and we pay for both instances. The db.m6g.large instance is also much bigger than the t4g.small EC2 instance, and it runs 24 hours a day.

**2. Change the RDS deployment from Multi-AZ to Single-AZ. How does the RDS cost change, and what do you lose?**

With Single-AZ, the RDS cost drops to about half, around SINGLE_AZ_COST USD per month, because there is no standby instance and storage is only counted once. What we lose is high availability. If the Availability Zone or the database instance fails, there is no automatic failover to a standby, so the application is down until the database is recovered. Maintenance and backups can also cause short interruptions.

**3. Why is Daily spike traffic (1 instance, 2 at peak) cheaper than running 2 instances all the time?**

With On-Demand pricing we pay only for the hours each instance runs. With Daily spike traffic, the second instance runs only during the peak hours on weekdays. Two instances all the time would bill 2 × 730 hours each month. Our workload bills 730 hours for the baseline plus only a few peak hours for the second instance, so we pay for extra capacity only when the traffic needs it.

**4. Why is it useful to estimate the cost of an architecture before deploying it?**

It shows the monthly and yearly cost before we spend any money, so we can check that the design fits our budget. It shows which service is the most expensive, so we can compare options, such as Single-AZ or Multi-AZ, instance sizes, or Savings Plans and On-Demand. It helps avoid surprise bills, and the shared link and CSV make it easy to discuss the cost with a team or a client.
