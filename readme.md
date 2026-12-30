# Toto FSM — Lift Maintenance & Job Tracking System

A simple web app built to manage elevator and lift maintenance. It helps teams keep track of clients, lifts, repair tickets, technician work, and activity history in one place.

---

## How It Works

1. **Log In**  
   Users sign in as an **Admin**, **Technician**, or **Developer**. Every login and logout is automatically recorded.

2. **Personal Dashboard**  
   After logging in, each user only sees the menus and buttons meant for their role.

3. **Set Up Clients & Lifts (Admin)**  
   Admins add clients (such as buildings or hospitals), list all their lifts, and mark lifts as active or inactive.

4. **Create & Assign Jobs (Admin)**  
   When a lift has an issue or needs servicing, Admins create a job ticket, pick the client and lift, set the urgency, and assign a technician.

5. **On-Site Repair (Technician)**  
   The technician receives the job, checks in when they arrive, writes down the problem and fix, uploads photos as proof, and marks the job complete.

6. **Review & History (Admin)**  
   Admins review the finished work and photos, and can look back at the full history of actions taken in the system.

---

## Main Parts of the System

| Section | What It Does |
| :--- | :--- |
| **Users & Login** | Handles signing in, user roles (Admin, Technician, Developer), access control, and role-based home screens. |
| **Clients & Lifts** | Keeps a list of all clients, their contact details, and the lifts at each location. |
| **Job Tickets** | Lets Admins create tickets, assign technicians, check job status and priority, and view a timeline of each job. |
| **Activity History** | Keeps a record of logins, job updates, and admin actions so everything can be tracked. |

---

## Project Progress

### 1. Login & User Roles ✅
- Set up the three main user types: **Developer**, **Admin**, and **Technician**.
- Made sure all logins and logouts are safely tracked.

### 2. Access Control & Role Dashboards ✅
- Locked pages so users can only open what their role allows.
- Built a clean home dashboard with menus and cards tailored to each role.

### 3. Client & Lift Management ✅
- Built screens for Admins to add, view, and manage clients and their lifts.
- Added active/inactive switches for lifts and loaded sample lift data for **Hospital Serdang**.

### 4. Job Tickets & Technician Assignment ✅
- Built the job creation form (picking a client automatically shows that client's lifts).
- Built the job list page with color-coded priority, job type, and status tags.
- Built the job details page with a step-by-step vertical timeline and technician assignment.

### 5. Technician Check-In 🚧
- Notify technicians when they get a job and let them check in easily when they reach the site.

### 6. Photos, Job Completion & Admin Review 📋
- Let technicians upload proof photos, record the issue and fix, and close the job.
- Build screens for Admins to check and approve finished jobs.

### 7. History Viewer & Final Demo 📋
- Build a searchable activity log page to filter past actions.
- Run full testing across the app and prepare for the final probation demo.