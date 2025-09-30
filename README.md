# Internovate - Flutter Web Admin Panel 🚀

Welcome to the official admin panel for the **Internnovate** platform. This comprehensive web application is built with Flutter and provides administrators with complete control over the entire ecosystem, ensuring a seamless management experience across all devices.

![Dashboard Screenshot](assets/images/1.png)

---

## ✨ Core Features

This admin panel is packed with features designed for efficient and powerful platform management:

- **🔐 Authentication:** Secure login system for administrators with email/password and Google Sign-In options.

  ![Login Screen](assets/images/login.png)

- **📊 Dynamic Dashboard:** A real-time overview of key platform metrics, including total internships, pending applications, active hackathons, and user counts. The dashboard is fully responsive, providing an optimal viewing experience on both desktop and mobile.

  ![Dashboard Desktop View](assets/images/2.png)


- **📄 Professional Application Management:** A robust, paginated data table to view, manage, search, and filter all internship applications. Admins can view applicant details, verify payments, update statuses, and set internship durations.

  ![All Applications](assets/images/4.png)

- **📝 Detailed User Task Progress:** Track the task-by-task progress of each internee. Admins can view submitted links (LinkedIn, GitHub, etc.) and verify tasks to mark them as complete, which instantly updates the internee's progress bar.

  ![Task Progress](assets/images/5.png)

- **🗂️ Complete Internship Lifecycle Management:** A deeply nested and intuitive system for managing all educational content from start to finish:
    1.  **Categories:** Full CRUD for creating and managing high-level internship categories.
        ![Internship Categories](assets/images/6.png)
    2.  **Internships:** Within each category, admins can manage specific internships, including their descriptions, duration, and location.
        ![Internships in a Category](assets/images/7.png)
    3.  **Tasks:** For each internship, admins can define a clear set of tasks that internees must complete.
        ![Tasks for Internship](assets/images/8.png)

- **🏆 Full Hackathon Control:** Full CRUD functionality to announce, manage, and update details for both national and international hackathons.

  ![Hackathons](assets/images/11.png)


- **🖼️ Dynamic Banner System:** Easily add, update, and delete promotional banners. These banners are displayed in real-time on the user-facing mobile app to promote new internships and events.

  ![Manage Banners](assets/images/8.png)

- **✉️ User Communication Hub:**
    - **User Messages:** A dedicated screen to view and respond to messages and queries submitted by users through the "Contact Us" form.
      ![User Messages](assets/images/12.png)
    - **Push Notifications:** A powerful tool to send custom notifications via OneSignal to all users or target a specific user.

- **⚙️ System Settings & Profile:**
    - A centralized settings page to update the company's official contact and payment information.
      ![Settings](assets/images/13.png)
    - A personal profile screen for admins to update their own details, including their name, phone number, experience, bio, and profile picture.
      ![Edit Profile](assets/images/15.png)

- **✍️ Clean & Responsive Forms:** All data entry is done through clean, responsive, and user-friendly forms, ensuring a smooth management experience.

  ![Add New Task Form](assets/images/9.png)
  ![Edit Internship Form](assets/images/10.png)
  ![Edit Category Form](assets/images/14.png)
  ![Add New Banner Form](assets/images/3.png)

---

## 🛠️ Built With

- **Framework:** **Flutter (Web)**
- **State Management:** **GetX**
- **Database & Auth:** **Firebase** (Firestore, Authentication)
- **Media Storage:** **Cloudinary**
- **Push Notifications:** **OneSignal**

---

## 🚀 Getting Started

To get a local copy up and running, follow these simple steps.

### Prerequisites

-   Flutter SDK installed.
-   A code editor like VS Code or Android Studio.

### Installation & Setup

1.  **Clone the Repository:**
    ```bash
    git clone <your-repository-url>
    ```
2.  **Navigate to the Project Directory:**
    ```bash
    cd internovate-admin-panel
    ```
3.  **Install Dependencies:**
    ```bash
    flutter pub get
    ```
4.  **Configure Environment:**
    -   Add your Firebase configuration file (`google-services.json` or `firebase_options.dart`).
    -   Create a file `lib/api_key.dart` and add your sensitive keys (OneSignal, Cloudinary). Make sure to add this file to `.gitignore`.
    -   Place the OneSignal SDK files (e.g., `OneSignalSDKWorker.js`) in the `web` directory.

5.  **Run the App:**
    For the best development experience, run the app on a fixed port.
    ```bash
    flutter run -d chrome --web-port 5000
    ```
