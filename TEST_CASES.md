# VirtuHeritage - Sign Up & Login Test Cases

## Project: VirtuHeritage (Firebase Integration)
**Tested Platform:** Web (Chrome)  
**Firebase Project:** virtuheritage-4cbd9  
**Date:** December 9, 2025

---

## SIGN UP TEST CASES

### Test Case 1: Valid Sign Up
**Objective:** Create a new account with valid credentials

**Test Data:**
```
Full Name: Ahmed Khan
Email: ahmed.khan@example.com
Password: SecurePass123!
```

**Steps:**
1. Navigate to the Sign Up page
2. Enter Full Name: "Ahmed Khan"
3. Enter Email: "ahmed.khan@example.com"
4. Enter Password: "SecurePass123!"
5. Click "Sign Up" button

**Expected Result:**
- Success message: "Account created successfully"
- User is automatically redirected to Sign In screen after 700ms
- User data is stored in Firestore under 'users' collection

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 2: Sign Up with Weak Password
**Objective:** Verify system rejects weak passwords

**Test Data:**
```
Full Name: John Doe
Email: john.doe@example.com
Password: 123
```

**Steps:**
1. Navigate to Sign Up page
2. Enter Full Name: "John Doe"
3. Enter Email: "john.doe@example.com"
4. Enter Password: "123"
5. Click "Sign Up" button

**Expected Result:**
- Error message: "Password is too weak"
- User account is NOT created
- User stays on Sign Up page

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 3: Sign Up with Duplicate Email
**Objective:** Prevent duplicate account creation with same email

**Test Data:**
```
Full Name: Test User
Email: ahmed.khan@example.com (Already exists)
Password: NewPass123!
```

**Steps:**
1. Navigate to Sign Up page
2. Enter Full Name: "Test User"
3. Enter Email: "ahmed.khan@example.com"
4. Enter Password: "NewPass123!"
5. Click "Sign Up" button

**Expected Result:**
- Error message: "Email is already in use"
- User account is NOT created
- User stays on Sign Up page

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 4: Sign Up with Invalid Email Format
**Objective:** Validate email format

**Test Data:**
```
Full Name: Sarah Smith
Email: sarah.smith@invalid (Missing domain)
Password: ValidPass123!
```

**Steps:**
1. Navigate to Sign Up page
2. Enter Full Name: "Sarah Smith"
3. Enter Email: "sarah.smith@invalid"
4. Enter Password: "ValidPass123!"
5. Click "Sign Up" button

**Expected Result:**
- Error message: "Invalid email format"
- User account is NOT created
- User stays on Sign Up page

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 5: Sign Up with Empty Fields
**Objective:** Validate that all fields are mandatory

**Test Data:**
```
Full Name: (Empty)
Email: (Empty)
Password: (Empty)
```

**Steps:**
1. Navigate to Sign Up page
2. Leave all fields empty
3. Click "Sign Up" button

**Expected Result:**
- Error message: "Please fill all fields."
- User account is NOT created
- User stays on Sign Up page

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 6: Sign Up with Partial Empty Fields
**Objective:** Validate individual required fields

**Test Data:**
```
Full Name: Emma Watson
Email: (Empty)
Password: TestPass123!
```

**Steps:**
1. Navigate to Sign Up page
2. Enter Full Name: "Emma Watson"
3. Leave Email empty
4. Enter Password: "TestPass123!"
5. Click "Sign Up" button

**Expected Result:**
- Error message: "Please fill all fields."
- User account is NOT created
- User stays on Sign Up page

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 7: Sign Up - Password Visibility Toggle
**Objective:** Verify password visibility toggle works

**Steps:**
1. Navigate to Sign Up page
2. Enter Password: "TestPass123!"
3. Click the eye icon to toggle visibility

**Expected Result:**
- Password is shown/hidden correctly
- Password text switches between visible and masked
- Eye icon changes accordingly

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 8: Sign Up - Loading State
**Objective:** Verify loading indicator appears during signup

**Test Data:**
```
Full Name: Fast User
Email: fast.user@example.com
Password: FastPass123!
```

**Steps:**
1. Navigate to Sign Up page
2. Enter all valid data
3. Click "Sign Up" button
4. Observe button during request

**Expected Result:**
- Loading spinner appears on button
- Button is disabled during request
- All input fields are disabled
- After response, button returns to normal state

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

## LOGIN TEST CASES

### Test Case 9: Valid Login
**Objective:** Login with correct credentials

**Test Data:**
```
Email: ahmed.khan@example.com
Password: SecurePass123!
```

**Steps:**
1. Navigate to Sign In page
2. Enter Email: "ahmed.khan@example.com"
3. Enter Password: "SecurePass123!"
4. Click "Sign In" button

**Expected Result:**
- Success message: "Signed in successfully"
- User is redirected to Admin Dashboard after 500ms
- User data is loaded from Firestore
- Dashboard shows welcome message

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 10: Login with Wrong Password
**Objective:** Verify system rejects incorrect password

**Test Data:**
```
Email: ahmed.khan@example.com
Password: WrongPassword123!
```

**Steps:**
1. Navigate to Sign In page
2. Enter Email: "ahmed.khan@example.com"
3. Enter Password: "WrongPassword123!"
4. Click "Sign In" button

**Expected Result:**
- Error message: "Wrong password"
- User is NOT logged in
- User stays on Sign In page

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 11: Login with Non-existent Email
**Objective:** Verify system handles non-existent users

**Test Data:**
```
Email: nonexistent@example.com
Password: AnyPassword123!
```

**Steps:**
1. Navigate to Sign In page
2. Enter Email: "nonexistent@example.com"
3. Enter Password: "AnyPassword123!"
4. Click "Sign In" button

**Expected Result:**
- Error message: "No user found with this email"
- User is NOT logged in
- User stays on Sign In page

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 12: Login with Empty Email
**Objective:** Validate email field is mandatory

**Test Data:**
```
Email: (Empty)
Password: SecurePass123!
```

**Steps:**
1. Navigate to Sign In page
2. Leave Email empty
3. Enter Password: "SecurePass123!"
4. Click "Sign In" button

**Expected Result:**
- Error message: "Please enter both email and password."
- User is NOT logged in
- User stays on Sign In page

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 13: Login with Empty Password
**Objective:** Validate password field is mandatory

**Test Data:**
```
Email: ahmed.khan@example.com
Password: (Empty)
```

**Steps:**
1. Navigate to Sign In page
2. Enter Email: "ahmed.khan@example.com"
3. Leave Password empty
4. Click "Sign In" button

**Expected Result:**
- Error message: "Please enter both email and password."
- User is NOT logged in
- User stays on Sign In page

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 14: Login - Password Visibility Toggle
**Objective:** Verify password visibility toggle works on login

**Steps:**
1. Navigate to Sign In page
2. Enter Password: "SecurePass123!"
3. Click the eye icon to toggle visibility

**Expected Result:**
- Password is shown/hidden correctly
- Password text switches between visible and masked
- Eye icon changes accordingly

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 15: Login - Loading State
**Objective:** Verify loading indicator appears during login

**Test Data:**
```
Email: ahmed.khan@example.com
Password: SecurePass123!
```

**Steps:**
1. Navigate to Sign In page
2. Enter valid credentials
3. Click "Sign In" button
4. Observe button during request

**Expected Result:**
- Loading spinner appears on button
- Button is disabled during request
- Input fields are disabled
- After response, button returns to normal state

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 16: Navigate to Sign Up from Sign In
**Objective:** Verify navigation between pages works

**Steps:**
1. Navigate to Sign In page
2. Click "Sign Up" link at bottom

**Expected Result:**
- User is taken to Sign Up page
- All form fields are empty
- Page displays correctly

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 17: Navigate to Sign In from Sign Up
**Objective:** Verify navigation between pages works

**Steps:**
1. Navigate to Sign Up page
2. Click "Sign In" link at bottom

**Expected Result:**
- User is taken to Sign In page
- All form fields are empty
- Page displays correctly

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 18: Case Sensitivity in Email
**Objective:** Verify email is case-insensitive

**Test Data:**
```
Created with: ahmed.khan@example.com
Login with: AHMED.KHAN@EXAMPLE.COM
Password: SecurePass123!
```

**Steps:**
1. Sign up with lowercase email: "ahmed.khan@example.com"
2. Sign in with uppercase email: "AHMED.KHAN@EXAMPLE.COM"
3. Enter correct password

**Expected Result:**
- Login successful
- User is redirected to Admin Dashboard
- Firebase treats emails as case-insensitive

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 19: Login After Successful Signup
**Objective:** Verify user can login immediately after signup

**Test Data:**
```
Full Name: Lisa Cooper
Email: lisa.cooper@example.com
Password: CooperPass123!
```

**Steps:**
1. Sign up with above credentials
2. After redirect, login with same email and password
3. Try to access Admin Dashboard

**Expected Result:**
- Sign up succeeds
- Sign in succeeds immediately after
- User reaches Admin Dashboard
- User data loads correctly

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

### Test Case 20: Firebase Data Persistence
**Objective:** Verify user data is saved in Firestore

**Test Data:**
```
Full Name: Database Test
Email: db.test@example.com
Password: DbTestPass123!
```

**Steps:**
1. Sign up with above credentials
2. Go to Firebase Console
3. Navigate to Firestore Database
4. Check 'users' collection

**Expected Result:**
- User document exists in 'users' collection
- Document ID is user's UID
- Contains fields: uid, name, email, createdAt, updatedAt
- Data matches signup information

**Actual Result:** ✓ PASS/FAIL (to be filled after testing)

---

## SUMMARY TABLE

| Test Case # | Test Name | Status | Notes |
|---|---|---|---|
| 1 | Valid Sign Up | | |
| 2 | Weak Password | | |
| 3 | Duplicate Email | | |
| 4 | Invalid Email Format | | |
| 5 | Empty Fields | | |
| 6 | Partial Empty Fields | | |
| 7 | Password Visibility | | |
| 8 | Loading State (Signup) | | |
| 9 | Valid Login | | |
| 10 | Wrong Password | | |
| 11 | Non-existent Email | | |
| 12 | Empty Email | | |
| 13 | Empty Password | | |
| 14 | Password Visibility (Login) | | |
| 15 | Loading State (Login) | | |
| 16 | Navigate to Sign Up | | |
| 17 | Navigate to Sign In | | |
| 18 | Case Sensitivity | | |
| 19 | Login After Signup | | |
| 20 | Firebase Persistence | | |

---

## NOTES FOR TESTING

1. **Test Data:** Use realistic email addresses and passwords
2. **Firebase Console:** Keep open to verify data is being stored
3. **Browser Console:** Press F12 to see any JavaScript errors
4. **Network Tab:** Monitor API calls to Firebase
5. **Clear Cache:** Clear browser cache between test runs if needed
6. **Timestamps:** Note that createdAt and updatedAt use server timestamps

## EXPECTED BEHAVIORS

- ✅ All validation messages are clear and helpful
- ✅ Loading states prevent duplicate submissions
- ✅ Errors are displayed in red snackbars
- ✅ Success messages are displayed in green snackbars
- ✅ Redirects happen automatically after success
- ✅ All data persists in Firebase Firestore
- ✅ Password fields are properly secured (masked)
