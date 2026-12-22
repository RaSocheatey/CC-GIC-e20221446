# Cloud Lab 9 Submission — Amazon ECS

- **Student name:** RA SOCHEATEY
- **Student ID:** e20221446
- **Learner Lab user name:** voclabs/user5717372=RA_SOCHEATEY_2
- **Build environment used:** EC2 build instance (`ecs-instance`, Amazon Linux 2023, t2.micro, `LabInstanceProfile`). Cloud9 is not allowed in my Learner Lab account (`cloud9:CreateEnvironmentEC2` was denied).
- **Date completed:** 2026-12-22

## 1. Image in ECR

The image `latest` is in the private repository `ecs-container-repo`
(`717002727673.dkr.ecr.us-east-1.amazonaws.com/ecs-container-repo`), pushed at 2026-12-22 10:48.

![Image in ECR](images/01-ecr-image.png)

## 2. Target group health

`ecs-target-group` (target type IP, HTTP 5000) has two healthy targets: `172.31.29.126` in us-east-1a and `172.31.39.239` in us-east-1b.

![Target group health](images/02-target-health.png)

## 3. ECS service

`ecs-demo-service` in `ecs-demo-cluster` runs on Fargate with 2 desired and 2 running tasks.

![ECS service](images/03-ecs-service.png)

## 4. Load balancer

`ecs-demo-alb` is internet-facing in us-east-1a and us-east-1b, uses the security group `alb-sg`, and has the DNS name `ecs-demo-alb-1657564834.us-east-1.elb.amazonaws.com`.

![Load balancer](images/04-load-balancer.png)

## 5–6. Application in two Availability Zones

Opening `http://ecs-demo-alb-1657564834.us-east-1.elb.amazonaws.com` shows the zone of the task that answered. After a refresh in a new window, the zone changed from us-east-1a to us-east-1b.

![Application in us-east-1a](images/05-app-zone-a.png)

![Application in us-east-1b](images/06-app-zone-b.png)

## Application files

- [app/app.py](app/app.py)
- [app/Dockerfile](app/Dockerfile)

## Questions

**1. Put these in the order they happen and say what each does: `docker push`, `docker build`, `docker login`, `docker tag`.**

1. `docker login`: gets a temporary password from ECR (`aws ecr get-login-password`) and logs Docker in to my private registry, so I am allowed to upload to it.
2. `docker build`: reads the Dockerfile and builds the image `ecs-container-repo` (Python base image, my code, flask and requests installed).
3. `docker tag`: gives the local image its full ECR name, `<account>.dkr.ecr.us-east-1.amazonaws.com/ecs-container-repo:latest`, so Docker knows which registry and repository it belongs to.
4. `docker push`: uploads the image layers to the ECR repository under that name.

(`docker login` can also be done after `build` and `tag`; it only has to happen before `push`.)

**2. What is the difference between the ECR repository, the ECS task definition, a task and the ECS service?**

The ECR **repository** stores the Docker image (the packaged application). The **task definition** is the recipe that says how to run it: which image, how much CPU and memory, which port, which IAM roles. A **task** is one running copy of that task definition (here, one container with its own private IP). The **service** keeps the desired number of tasks running (2 here), replaces tasks that stop, spreads them over the subnets, and registers them in the load balancer's target group.

**3. `ecs-task-sg` allows port 5000 only from `alb-sg`. What would happen if you opened `http://<task-public-IP>:5000` directly in your browser? Why is this safer than allowing port 5000 from anywhere?**

The browser would not get a response: the request times out, because `ecs-task-sg` drops all traffic on port 5000 that does not come from something with `alb-sg`, which means only the load balancer. This is safer because users cannot bypass the load balancer: all traffic goes through one controlled entry point (port 80 on the ALB), the containers are not directly exposed to the internet, and the ALB health checks and traffic distribution always apply.

**4. Why must the target group use the target type IP addresses for Fargate tasks?**

Fargate tasks do not run on EC2 instances that I own, so there is no instance ID to register. With the `awsvpc` network mode each task gets its own network interface and private IP address, so the load balancer must send traffic to that IP and port 5000. A target group of type "Instances" cannot be used with Fargate.

**5. Stop one of the two tasks in the console (optional). What does the service do, and why?**

The service sees that only 1 task is running while the desired count is 2, so it starts a new task automatically. The stopped task is removed from the target group, and the new one is registered and receives traffic after it passes the health check. This happens because the service's job is to keep the desired number of healthy tasks running.

## Problems and how I solved them (optional)

- Cloud9 could not be created (`not authorized to perform cloud9:CreateEnvironmentEC2`). I used an EC2 instance with `LabInstanceProfile` as the build machine instead.
- The first EC2 instance could not be reached with EC2 Instance Connect. I checked that the default VPC route table had `0.0.0.0/0 → igw`, launched a new instance in the default VPC in us-east-1a with a public IP, and waited for 2/2 status checks.
- Creating the task definition showed `Access denied to iam:CreateRole`. The Learner Lab cannot create roles, so I selected the existing `LabRole` as task execution role.
- The service first started with 1 desired task. I updated the service to 2 desired tasks.
- The browser kept showing the same zone, because it reuses the same connection. A hard refresh or a new private window opened a new connection to the other task.


## Clean up

- [ ] ECS service and cluster deleted.
- [ ] Load balancer and target group deleted.
- [ ] Cloud9 environment (or EC2 build instance) deleted.
- [ ] ECR repository deleted.
- [ ] Security groups `ecs-task-sg` and `alb-sg` deleted.