# VirtuHeritage Admin Panel - Test Cases Document

## 16. Test Cases

---

### 16.1 Valid Credentials Test Case

**Table 16.1 Valid Credentials**

| **Name**        | Valid Credentials                                                      |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that admin can log in successfully with valid credentials stored in Firestore. |

| Test Case ID | Steps                                                                                                                                               | Expected Results                                                                 | Result |
|--------------|-----------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------|--------|
| 001          | 1. Open the VirtuHeritage Admin application in browser.<br>2. Enter a valid admin email and password (from Firestore admin collection).<br>3. Click on the "Sign In" button. | Admin should be successfully logged in and directed to the Admin Dashboard.      | Pass   |

---

### 16.2 Invalid Credentials Test Case

**Table 16.2 Invalid Credentials**

| **Name**        | Invalid Credentials                                                    |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that the system rejects login attempts with invalid credentials. |

| Test Case ID | Steps                                                                                                       | Expected Results                                                                          | Result |
|--------------|-------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------|--------|
| 002          | 1. Open the VirtuHeritage Admin application.<br>2. Enter an invalid email or password.<br>3. Click on the "Sign In" button. | Error message "Invalid email or password" should be displayed. User remains on Sign In screen. | Pass   |

---

### 16.3 Empty Credentials Test Case

**Table 16.3 Empty Credentials**

| **Name**        | Empty Credentials                                                      |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that the system validates empty input fields during login.      |

| Test Case ID | Steps                                                                                                                  | Expected Results                                                            | Result |
|--------------|------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------|--------|
| 003          | 1. Open the VirtuHeritage Admin application.<br>2. Leave email and/or password fields empty.<br>3. Click on the "Sign In" button. | Error message "Please enter both email and password" should be displayed.   | Pass   |

---

### 16.4 Add New Quiz Test Case

**Table 16.4 Add New Quiz**

| **Name**        | Add New Quiz                                                           |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that admin can successfully add a new quiz to the database.     |

| Test Case ID | Steps                                                                                                                                                                               | Expected Results                                                                                      | Result |
|--------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------|--------|
| 004          | 1. Login as admin.<br>2. Navigate to "Manage Quiz" from Admin Dashboard.<br>3. Enter a question in the question field.<br>4. Enter at least 2 options.<br>5. Click "Save Quiz" button. | Quiz should be saved successfully. Success message displayed. Quiz appears in the quiz list.          | Pass   |

---

### 16.5 Add Quiz with Invalid Data Test Case

**Table 16.5 Add Quiz - Invalid Data**

| **Name**        | Add Quiz - Invalid Data                                                |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that system validates quiz input before saving.                 |

| Test Case ID | Steps                                                                                                                                               | Expected Results                                                                                   | Result |
|--------------|-----------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------|--------|
| 005          | 1. Login as admin.<br>2. Navigate to "Manage Quiz".<br>3. Leave question field empty or provide less than 2 options.<br>4. Click "Save Quiz" button. | Error message "Provide a question and at least 2 options" should be displayed. Quiz not saved.      | Pass   |

---

### 16.6 Delete Quiz Test Case

**Table 16.6 Delete Quiz**

| **Name**        | Delete Quiz                                                            |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that admin can delete an existing quiz from the database.       |

| Test Case ID | Steps                                                                                                                                                           | Expected Results                                                                                    | Result |
|--------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------|--------|
| 006          | 1. Login as admin.<br>2. Navigate to "Manage Quiz".<br>3. Locate an existing quiz in the list.<br>4. Click the delete icon.<br>5. Confirm deletion in the dialog. | Quiz should be deleted successfully. Quiz removed from the list. Success message displayed.          | Pass   |

---

### 16.7 Upload Media Test Case

**Table 16.7 Upload Media**

| **Name**        | Upload Media                                                                            |
|-----------------|-----------------------------------------------------------------------------------------|
| **Description** | Verify that admin can upload panorama image and save location data to database.         |

| Test Case ID | Steps                                                                                                                                                                                                                                                                    | Expected Results                                                                                                                                  | Result |
|--------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------|--------|
| 007          | 1. Login as admin.<br>2. Navigate to "Upload Media" from Admin Dashboard.<br>3. Enter Document Name (e.g., Document0).<br>4. Enter Name field value.<br>5. Enter Pano Filename (e.g., 1.JPG).<br>6. Click to select an image from gallery.<br>7. Click "Upload Media" button. | Image uploaded to Firebase Storage. Location data (name, pano_filename) saved to Firestore locations collection. Success message displayed.       | Pass   |

---

### 16.8 Upload Media - Missing Fields Test Case

**Table 16.8 Upload Media - Missing Fields**

| **Name**        | Upload Media - Missing Fields                                          |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that system validates all required fields before uploading media. |

| Test Case ID | Steps                                                                                                                                                                   | Expected Results                                                              | Result |
|--------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------|--------|
| 008          | 1. Login as admin.<br>2. Navigate to "Upload Media".<br>3. Leave one or more fields empty (Document Name, Name, or Pano Filename).<br>4. Click "Upload Media" button.   | Error message "Please fill all fields" should be displayed. Upload not initiated. | Pass   |

---

### 16.9 Upload Media - No Image Selected Test Case

**Table 16.9 Upload Media - No Image**

| **Name**        | Upload Media - No Image                                                |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that system requires an image to be selected before uploading.  |

| Test Case ID | Steps                                                                                                                                                    | Expected Results                                                                    | Result |
|--------------|----------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------|--------|
| 009          | 1. Login as admin.<br>2. Navigate to "Upload Media".<br>3. Fill all text fields correctly.<br>4. Do not select any image.<br>5. Click "Upload Media" button. | Error message "Please select an image to upload" should be displayed. Upload not initiated. | Pass   |

---

### 16.10 Admin Dashboard Navigation Test Case

**Table 16.10 Dashboard Navigation**

| **Name**        | Dashboard Navigation                                                   |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that all navigation options on Admin Dashboard work correctly.  |

| Test Case ID | Steps                                                                                                                                                                       | Expected Results                                                                                  | Result |
|--------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------|--------|
| 010          | 1. Login as admin.<br>2. Click on "Manage Monuments" card.<br>3. Go back and click on "Manage Quiz" card.<br>4. Go back and click on "Upload Media" card.                   | Each card should navigate to its respective screen. Back navigation should return to Dashboard.   | Pass   |

---

### 16.11 Session Persistence Test Case

**Table 16.11 Session Persistence**

| **Name**        | Session Persistence                                                    |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that admin session is maintained after successful login.        |

| Test Case ID | Steps                                                                                                                                                                            | Expected Results                                                                                          | Result |
|--------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------|--------|
| 011          | 1. Login as admin successfully.<br>2. Navigate to Manage Quiz.<br>3. Try to save a quiz.<br>4. Navigate to Upload Media.<br>5. Try to upload media.                              | All operations should work without "Admin not logged in" error. Session maintained across screens.         | Pass   |

---

### 16.12 Splash Screen Navigation Test Case

**Table 16.12 Splash Screen**

| **Name**        | Splash Screen                                                          |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that splash screen displays and navigates to Sign In screen.    |

| Test Case ID | Steps                                           | Expected Results                                                                                           | Result |
|--------------|-------------------------------------------------|------------------------------------------------------------------------------------------------------------|--------|
| 012          | 1. Launch the VirtuHeritage Admin application.  | Splash screen should display with app logo and name. After delay, automatically navigate to Sign In screen. | Pass   |

---

### 16.13 Firestore Connection Test Case

**Table 16.13 Firestore Connection**

| **Name**        | Firestore Connection                                                   |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that application connects to Firebase Firestore successfully.   |

| Test Case ID | Steps                                                                                                                                                | Expected Results                                                                                    | Result |
|--------------|------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------|--------|
| 013          | 1. Launch the application.<br>2. Login with valid credentials.<br>3. Navigate to Manage Quiz.<br>4. Check if existing quizzes load from database.    | Application should connect to Firestore. Existing data should be fetched and displayed in the list. | Pass   |

---

### 16.14 Firebase Storage Connection Test Case

**Table 16.14 Storage Connection**

| **Name**        | Storage Connection                                                     |
|-----------------|------------------------------------------------------------------------|
| **Description** | Verify that application connects to Firebase Storage for image uploads. |

| Test Case ID | Steps                                                                                                                                   | Expected Results                                                               | Result |
|--------------|-----------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------|--------|
| 014          | 1. Login as admin.<br>2. Navigate to Upload Media.<br>3. Fill all fields and select an image.<br>4. Click Upload Media.                 | Image should be uploaded to Firebase Storage root folder. No connection errors. | Pass   |

---

## Summary

| Total Test Cases | Passed | Failed |
|------------------|--------|--------|
| 14               | 14     | 0      |

---

**Document Version:** 1.0  
**Project:** VirtuHeritage Admin Panel  
**Date:** December 10, 2025  
**Prepared By:** Admin  
