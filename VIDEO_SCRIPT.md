# LUXE FASHION — Video Demonstration Script (3–5 Minutes)

> **How to use this:** Read the **SAY** lines aloud. Follow the **DO** lines on screen.
> Replace anything in [BRACKETS] with your own details. Target length: 4 minutes.
> Tip: record the screen with the app already installed and Firebase Console open in a second tab/window.

---

## SECTION 1 — Student Introduction (0:00 – 0:25)

**DO:** Show your face (webcam) or the app splash screen.

**SAY:**
> "Hello, my name is [YOUR NAME], [student ID / course / batch if required]. In this video I'll be demonstrating my project, **LUXE FASHION** — a complete fashion e-commerce mobile application built with **Flutter** and a full **Firebase** backend. Let me walk you through the app and show how every feature works end-to-end with real cloud data."

---

## SECTION 2 — Application Overview (0:25 – 0:55)

**DO:** Slowly scroll the Home screen — hero banner, featured carousel, categories, featured grid.

**SAY:**
> "LUXE FASHION is an Android app for browsing and buying fashion products. It's built using the **MVVM architecture** with **Riverpod** for state management. The backend uses three Firebase services: **Firebase Authentication** for user accounts, **Cloud Firestore** for all the data — products, categories, carts, orders — and **Cloud Storage** for images. The key features include user authentication, a product catalogue, search and filtering, a persistent shopping cart, checkout and order history, a profile section, and a wishlist. Importantly, the product catalogue is created **automatically through code** when the app first runs — no manual data entry in the Firebase console."

---

## SECTION 3 — Login / Register (0:55 – 1:40)

**DO:** Log out if logged in, so you're on the Login screen.

**SAY:**
> "Let's start with authentication. Here is the **login screen**. If a user doesn't have an account, they can register."

**DO:** Tap "Create an account". Fill the register form (name, email, phone, password, confirm). Submit.

**SAY:**
> "On the **register screen** I'll enter a name, email, phone number, and password. The form validates every field — for example, the email format and the password length. When I submit, the app creates a new user in **Firebase Authentication** and writes a profile document into **Firestore** at the same time."

**DO:** After it logs in, briefly switch to the Firebase Console → Authentication tab to show the new user, then Firestore → `users` collection to show the profile doc.

**SAY:**
> "And here in the Firebase console you can see the new account under **Authentication**, and the matching profile document in the **users** collection in Firestore. Sessions also persist, so the user stays logged in after closing the app."

---

## SECTION 4 — Product Browsing (1:40 – 2:25)

**DO:** Go to Home → open a category → scroll the product grid.

**SAY:**
> "Now let's browse products. The catalogue was **seeded automatically** — four categories and twenty-four products — all loaded from Firestore. I can filter by category using these chips."

**DO:** Tap category chips to filter. Then use search (if visible) or open a product.

**SAY:**
> "I can filter by Dresses, Outerwear, Shoes, or Accessories, and the app also supports keyword search and sorting by price or name. Let me open a product to see the details."

**DO:** Tap a product → show the Product Detail screen (image, price, description, add to cart).

**SAY:**
> "On the **product detail** screen we see the high-resolution image, the price, a full description, and an **Add to Cart** button. All of this data is coming live from Cloud Firestore."

---

## SECTION 5 — Cart and Checkout (2:25 – 3:25)

**DO:** Add this product to cart. Add one or two more products. Open the Cart tab.

**SAY:**
> "I'll add this item to the cart, and a couple more. Notice the **cart badge** in the bottom navigation updates with the item count."

**DO:** In Cart, change a quantity with the stepper, remove an item, show the totals.

**SAY:**
> "In the **cart**, I can increase or decrease quantities, or remove an item. The app calculates the subtotal, delivery fee, and total automatically. This cart is saved **per user in Firestore**, so it's restored if I log out and back in, and it stays in sync across sessions."

**DO:** Tap "Proceed to checkout". Fill delivery details. Place the order.

**SAY:**
> "Now I'll proceed to **checkout**. I enter my delivery details — name, phone, address — which are validated, and then I place the order. When the order is placed, the app writes an **order document** to Firestore with a timestamp and clears the cart automatically."

---

## SECTION 6 — Order History (3:25 – 3:55)

**DO:** Go to the Orders tab. Show the order you just placed. Open it for detail if available.

**SAY:**
> "Here in **Order History**, the order I just placed appears immediately, with its items, total, status, and date — sorted with the most recent first. Each user only sees their **own** orders, which is enforced by the Firestore security rules."

---

## SECTION 7 — Firebase Integration (3:55 – 4:30)

**DO:** Switch to Firebase Console. Show Firestore collections: `users`, `products`, `categories`, `orders`, and the new order doc. Briefly show the Rules tab.

**SAY:**
> "Let's confirm the Firebase integration in the console. In **Cloud Firestore** you can see all the collections: **users**, **products**, **categories**, and **orders** — including the order I just created. The **settings** collection holds the seeding flag and app config. Under the **Rules** tab, you can see the **security rules** that make sure each user can only access their own cart, orders, and profile, while the product catalogue is public to read. Profile images are stored in **Cloud Storage**. So every action in the app is backed by real, secure cloud data."

---

## SECTION 8 — Run on Device / Closing (4:30 – 5:00)

**DO:** Show the app running on the physical device / emulator (you can show the device screen or `flutter run` terminal output).

**SAY:**
> "This whole demonstration is running on a real **Android device** [or 'an Android emulator'], built and deployed with **Flutter**. To summarise: LUXE FASHION is a fully functional fashion store with authentication, an auto-seeded product catalogue, a persistent cart, checkout, order history, profiles, and a wishlist — all powered by Firebase with secure, owner-based access control. Thank you for watching."

---

## QUICK CHECKLIST (record these in order)

- [ ] Intro (name + project)
- [ ] Home overview scroll
- [ ] Register a new account
- [ ] Show new user in Firebase Auth + Firestore `users`
- [ ] Browse + filter categories
- [ ] Open a product detail
- [ ] Add 2–3 items to cart
- [ ] Edit quantity / remove in cart
- [ ] Checkout + place order
- [ ] Show order in Order History
- [ ] Firebase Console: Firestore collections + Rules tab
- [ ] Show running on device / emulator
- [ ] Closing summary

---

## RECORDING TIPS

- **Speak slowly and clearly.** 4 minutes of this script is comfortable; don't rush.
- **Pre-stage data:** have one previous order already placed so Order History isn't empty even if the live order is delayed.
- **Two windows:** keep the Firebase Console open in advance so switching is instant.
- **Stable network:** Firestore reads/writes need internet — test once before the real recording.
- **Screen recording tools:** Windows **Xbox Game Bar** (Win+G), OBS Studio, or `scrcpy` to mirror the phone to your PC for a clean capture.
- **If using the emulator:** start it before recording so it's warm.
- **Keep it 3–5 min:** if you're over, trim the Firebase Console section to ~20 seconds.
