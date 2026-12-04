# Midterm Practical Exam — Variant 12 (Allow-List Network ACLs and an Incident IP Block)

- **Student name:** RA SOCHEATEY
- **Student ID:** e20221446
- **Learner Lab user name:** voclabs/user5717372=RA_SOCHEATEY
- **Blocked public IP:** 117.20.116.100
- **Date completed:** 2026-12-04

## 1. Custom VPC
![fw-vpc subnets and route table](images/01-fw-vpc-subnets.png)

## 2. Allow-List NACLs
![fw-web-nacl rules](images/02-fw-web-nacl-rules.png)
![fw-app-nacl rules](images/03-fw-app-nacl-rules.png)

## 3. Acceptance Tests
![Internet 8080 blocked despite fw-app-sg](images/04-app-8080-blocked.png)
![Web to app and software updates](images/05-web-to-app-and-updates.png)
![Web tier through the browser](images/06-browser-web-tier.png)

## 4. Incident Block
![DENY rule for my /32](images/07-block-my-ip-rule.png)
![Browser blocked, CloudShell allowed](images/08-blocked-vs-cloudshell.png)

## 5. README Question
**Why no Security Group could do it (1–3 sentences):**
Security Groups only support ALLOW rules, so they cannot deny one IP address while still allowing 0.0.0.0/0 on port 80. A Network ACL supports explicit DENY rules evaluated in rule-number order (lowest first), so my DENY rule 90 for 117.20.116.100/32 is matched before ALLOW rule 100 for everyone else.

## Clean-Up Confirmation
- [x] `fw-web`, `fw-app`, `fw-web-sg`, `fw-app-sg`, `fw-igw`, and `fw-vpc` (with both NACLs) deleted.