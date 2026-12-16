# LuxeDrive — Luxury Car Rental Management System

![LuxeDrive Banner](web/assets/images/banner/hero.jpg)

**LuxeDrive** is a full-stack Java Web application for managing luxury and exotic car rentals (Rolls-Royce, Bentley, Mercedes-Maybach, Porsche, Lamborghini, Ferrari, Aston Martin, Land Rover). Built as the final project for **PRJ301 – Java Web Application Development** at **FPT University** (Group 1 — Class SE2050).

---

## Key Features

### 1. Authentication & Role-Based Access Control (RBAC)
- Supports 4 distinct roles: **Guest**, **Customer**, **Staff**, and **Administrator**.
- Custom `AuthFilter` middleware protecting admin, staff, and customer routes.
- Full account lifecycle: Login, Registration, Profile & Password management, Google quick sign-in, and **Forgot Password** via HTML email (**Jakarta Mail SMTP**).

### 2. Luxury Fleet Discovery & Comparison
- Browse, search, and filter vehicles by brand, category, price, and availability.
- Detailed vehicle inspection page with **4-angle gallery**, specifications, and **side-by-side car comparison**.
- Verified customer reviews (restricted strictly to customers with completed bookings).

### 3. 4-Step Rental Booking, Online Payment & E-Contract
- Interactive 4-step booking flow with dynamic pricing and add-on services (Chauffeur, VIP Comprehensive Insurance, Airport/Doorstep Delivery).
- Online payment confirmation supporting **30% Deposit** or **100% Full Payment** via dynamic **VietQR** banking QR code and Sandbox card gateway.
- Automatic legal rental contract generation (`HD-LUXE-2026-000X`) supporting **Electronic Signature (E-Contract)** and printable paper contracts, with a safety gate preventing vehicle handover until the contract is signed.

### 4. Staff Operations Portal
- Manage incoming bookings through the full lifecycle (`Pending → Confirmed → Ongoing → Completed / Cancelled`).
- Contract verification, deposit confirmation, vehicle handover, and return inspection workflow.
- Customer review moderation and official concierge replies.

### 5. Administrator Management Portal
- Dashboard with revenue & fleet KPI analytics.
- Full CRUD management for **Car Fleet**, **Brands & Service Add-ons**, **User Accounts & Roles**, and **Customer Reviews**.

---

## Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Backend** | Java SE 17+, Jakarta EE (Servlet 6.0, JSP, JSTL, Custom Taglibs, Jakarta Mail) |
| **Architecture** | MVC (Model – View – Controller), DAO Pattern, Servlet Filter (`AuthFilter`) |
| **Database** | Microsoft SQL Server (3NF Relational Schema — 6 tables), JDBC (`sqljdbc42`) |
| **Frontend** | HTML5, CSS3, Bootstrap, JavaScript |
| **Server & Tools** | Apache Tomcat 10.1+, Apache Ant, NetBeans IDE, VietQR |

---

## Database Architecture

The database follows **3NF normalization** across 6 core tables (`Account`, `Brand`, `Car`, `ServiceAddon`, `Booking`, `Review`), defined in [`LuxeDrive_DB_Setup.sql`](LuxeDrive_DB_Setup.sql).

![LuxeDrive Chen ERD](web/assets/images/erd_chen_luxedrive.svg)

---

## Getting Started

### Prerequisites
- **JDK 17+**
- **Apache Tomcat 10.1+** (Jakarta EE namespace `jakarta.servlet.*`)
- **Microsoft SQL Server** (running on port `1433`)
- **NetBeans IDE** (or Ant)

### Setup Instructions

1. **Clone the repository**
   ```bash
   git clone https://github.com/xuantruong2135/LuxeDrive.git
   ```

2. **Initialize the Database**
   - Open SQL Server Management Studio (SSMS) and run [`LuxeDrive_DB_Setup.sql`](LuxeDrive_DB_Setup.sql) to create the `LuxeDrive` database, tables, and seed data.

3. **Configure Database Connection**
   - Update your SQL Server credentials in `src/java/dal/DBContext.java` if different from the local default (`sa` / `123`).

4. **Configure Email SMTP (Optional — for Forgot Password)**
   - Set the following environment variables before starting Tomcat:
     - `LUXEDRIVE_SMTP_EMAIL` — Your Gmail address
     - `LUXEDRIVE_SMTP_PASS` — Your Gmail App Password

5. **Build & Run**
   - Open the project in NetBeans IDE, configure **Apache Tomcat 10.1+** as the server, and click **Run**.

### Demo Accounts (Seed Data)
| Role | Username | Password |
| :--- | :--- | :--- |
| Administrator | `admin` | `Admin@123` |
| Staff | `staff` | `Staff@123` |
| Customer | `khachhang` | `123456` |

---

## Team & Contributions (Group 1 — SE2050, FPT University)

- **Phạm Xuân Trường (Team Leader — HE194275):** Database architecture design (SQL Server 3NF & Chen ERD), `DBContext`, full authentication & RBAC security (`LoginServlet`, `RegisterServlet`, `ForgotPasswordServlet`, `GoogleAuthServlet`, `AuthFilter`), `EmailService` (Jakarta Mail), 4-step `BookingServlet`, `PaymentServlet` (VietQR/Sandbox), and E-Contract (`BookingDetailServlet`).
- **Nguyễn Đức Tuấn (HE194678):** Vehicle discovery, 4-angle gallery & comparison module (`CarDAO`, `BrandDAO`, `CarListServlet`, `CarDetailServlet`, `CarCompareServlet`).
- **Nguyễn Văn Tấn (HE191691):** Admin management portal, KPI reporting & JSTL custom taglibs (`AdminDashboardServlet`, `AdminCarServlet`, `AdminBrandServiceServlet`, `AdminUserServlet`).
- **Ngô Sĩ Hoàn (HE190262):** Staff operations workflow, booking lifecycle handover gate, review moderation & user profile (`StaffDashboardServlet`, `BookingDAO`, `ReviewDAO`, `ReviewServlet`, `AdminReviewServlet`, `ProfileServlet`).
