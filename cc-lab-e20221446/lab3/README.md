# Lab 3 — Understanding AWS Storage Options

- **Student name:** RA SOCHEATEY
- **Student ID:** e20221446
- **Learner Lab user name:** voclabs/user5717372=RA_SOCHEATEY_2
- **Date completed:** 2026-11-27

## Part 2.1: Amazon S3

**Bucket list**

[![Bucket list](images/01-s3-bucket-list.png)](images/01-s3-bucket-list.png)

**Uploaded files**

[![Uploaded files](images/02-s3-objects.png)](images/02-s3-objects.png)

**Static website**

[![Static website](images/03-s3-website.png)](images/03-s3-website.png)

## Part 2.2: Amazon EBS

**Volumes page**

[![Volumes page](images/04-ebs-volumes.png)](images/04-ebs-volumes.png)

**Attached volume (`lsblk`)**

[![lsblk](images/05-ebs-lsblk.png)](images/05-ebs-lsblk.png)

Which device name did your volume get (`xvdf`, `nvme1n1`, ...)?

My volume got **`nvme1n1`**. I attached it as `/dev/sdf`, but `t3.medium` is a Nitro instance, so EBS volumes appear as NVMe devices instead of `xvdf`. The root disk was `nvme0n1`.

**File read on instance-2**

[![File read on instance-2](images/06-ebs-second-instance.png)](images/06-ebs-second-instance.png)

## Part 2.3: Amazon EFS

**File system and mount targets**

[![EFS file system](images/07-efs-file-system.png)](images/07-efs-file-system.png)

**File created on instance-1**

[![Write on instance-1](images/08-efs-write.png)](images/08-efs-write.png)

**File listed on instance-3**

[![Read on instance-3](images/09-efs-read.png)](images/09-efs-read.png)

## Questions

**1. After you turned on static website hosting, the endpoint first answered 403 Forbidden. Why, and what changed after you added the bucket policy?**

S3 buckets and objects are private by default. Turning off Block Public Access only removed the safeguard that blocks public permissions. Nothing gave anonymous visitors permission to read the objects yet, so S3 refused the request with 403. The bucket policy allowed `s3:GetObject` for everyone (`"Principal": "*"`) on every object in the bucket (`arn:aws:s3:::static-web-bucket-717002727673/*`). After that, the website endpoint could read and serve `index.html`.

**2. `testfile.txt` was still there after you moved Backup Volume to `instance-2`. What would have happened to a file saved on `instance-1`'s root volume after terminating `instance-1`?**

The file would be lost. A root volume has "Delete on termination" turned on by default, so it is deleted together with the instance. Backup Volume was an additional volume. Additional volumes are not deleted when an instance is terminated, so their data persists independently of the instance. I saw this when I terminated my first two instances: their root volumes disappeared, but Backup Volume stayed and became Available again.

**3. Why did you run `mkfs` on `instance-1` but not on `instance-2`?**

A new EBS volume is raw, unformatted block storage, so it needed an ext4 file system before Linux could mount it. Before formatting, `sudo file -s /dev/nvme1n1` showed `data`, which means the disk was empty. On instance-2 the volume already had the ext4 file system and `testfile.txt` (`lsblk -f` showed `ext4`). Running `mkfs` again would have created a new, empty file system and erased the file.

**4. Why could `instance-1` and `instance-3` use the EFS file system at the same time, when an EBS volume had to be detached first? Why did they have to be in the subnets of the mount targets?**

EFS is a network file system. Instances access it over the network using NFS, and EFS handles file locking and consistency, so many instances can mount it at the same time. An EBS volume is a block device attached to one instance, like a hard disk. A normal file system such as ext4 is not designed to be mounted by two servers at once, so it had to be detached from instance-1 before it could be attached to instance-2.

Each instance reaches EFS through the mount target in its own Availability Zone. A mount target is a network interface with an IP address in a subnet. instance-1 (us-east-1a) used the mount target in `subnet-02b66785f63d9c035`, and instance-3 (us-east-1b) used the one in `subnet-089a3a73c9b9e3513`. Without a mount target in the instance's zone and VPC, the mount fails.

**5. For each need, choose S3, EBS or EFS and give one reason:**

- **(a) A website's images → S3.** It is cheap, highly durable object storage that serves files directly over HTTP and scales to any number of files.
- **(b) The disk of a database server → EBS.** It is low-latency block storage attached to one instance, with high-IOPS options (gp3, io2) suited to databases.
- **(c) A folder shared by several web servers → EFS.** Many instances can mount the same file system at the same time over NFS and see the same files.

## Problems and how I solved them

- **Instance Connect failed (no public IP, "not in public subnet").** My first instances were launched in `RDS-Pvt-subnet-1`, a private subnet that Learner Lab creates for databases (route table `RDS-Pvt-rt`, no internet gateway). In VPC → Subnets I checked the *Internet access* and *Default subnet* columns and found the default public subnets: `subnet-02b66785f63d9c035` (us-east-1a) and `subnet-089a3a73c9b9e3513` (us-east-1b). I terminated the instances and relaunched them there with auto-assign public IP enabled.
- **The lab says the volume is `xvdf`, but `lsblk` showed `nvme1n1`.** On the Nitro-based `t3.medium`, EBS volumes are NVMe devices, so I used `/dev/nvme1n1` in `mkfs` and `mount`.
- **Pasting several lines after `sudo su` lost the other commands.** `sudo su` opens a new shell, so the remaining pasted lines did not run in it. I ran those commands one line at a time instead.
- **The efs-utils build failed with `exit status: 101`.** `df -h /` showed the 8 GiB root disk was 100% full. I increased the root volume to 20 GiB (EC2 → Volumes → Modify volume) and grew it online with `sudo growpart /dev/nvme0n1 1` and `sudo resize2fs /dev/nvme0n1p1`. My first resize went to the wrong volume because I had swapped the volume names. I found the right one with `ls -l /dev/disk/by-id/ | grep nvme0n1`, which shows the volume ID of the root disk.
- **The instances shut down in the middle of the build.** The Learner Lab session timer ran out, so instances were stopped and the console showed "not authorized" (`voc-cancel-cred`). I clicked Start Lab again, opened a new console, started the instances, and reran `./build-deb.sh`, which continued where it had stopped.

## AI note

I used Claude (an AI assistant) for step-by-step guidance during the lab. One suggestion was that on `t3.medium` the EBS volume would appear as `nvme1n1` instead of `xvdf`. I checked this by running `lsblk` and confirming that the 8G disk with no partitions and no mount point was `nvme1n1`, and with `sudo file -s /dev/nvme1n1` (output `data`) before formatting. When the build failed, it suggested the disk might be full. I checked with `df -h /`, which showed 100% used.

## Clean up

- [x] Terminate instances `instance-1`, `instance-2`, and `instance-3`
- [x] Delete `clab-efs` and **Backup Volume**
- [x] Delete security groups `efs-sg` and `ec2instances-sg`
- [x] Empty and delete the S3 bucket