# Unisell - University Second-hand Marketplace

**Unisell** is a secure, community-driven marketplace application designed specifically for university students. It provides a trusted platform for buying and selling second-hand items within the campus ecosystem, ensuring safety and reliability through verified user profiles and a secure payment infrastructure.

## 🚀 Key Features

*   **🎓 University Verified Network**: Connect with verified students from your university.
*   **🛡️ Secure Payment System (Escrow)**:
    *   Buyers pay through the app, but funds are held securely.
    *   Sellers are paid **only after** the buyer confirms they have received the item.
    *   Protects both parties from fraud and scams.
*   **📦 Easy Product Listings**: Snap a photo, add a description, and list your items in seconds.
*   **💬 Real-time Chat**: Integrated messaging system to ask questions and arrange meetups.
*   **👤 User Profiles**: Build trust with profile ratings and transaction history.
*   **🎨 Modern UI**: beautifully designed safe and user-friendly interface.

## 🛠️ Tech Stack

*   **Frontend**: Flutter (Dart)
*   **Backend**: Supabase
    *   Authentication (Email/Password)
    *   Database (PostgreSQL)
    *   Storage (Images)
    *   Realtime (Chat)

## 📸 Screenshots

| Home & Feed | Product Details | Secure Payment | Profile |
|:---:|:---:|:---:|:---:|
| *(Add Screenshot)* | *(Add Screenshot)* | *(Add Screenshot)* | *(Add Screenshot)* |

## 🏁 Getting Started

### Prerequisites

*   Flutter SDK installed ([Installation Guide](https://docs.flutter.dev/get-started/install))
*   Supabase Account and Project

### Installation

1.  **Clone the repository**
    ```bash
    git clone https://github.com/emreeulpnr/unisell.git
    cd unisell
    ```

2.  **Install dependencies**
    ```bash
    flutter pub get
    ```

3.  ** rigorous Environment Setup**
    Create a `.env` file in the root directory and add your Supabase credentials:
    ```env
    SUPABASE_URL=your_supabase_url
    SUPABASE_ANON_KEY=your_supabase_anon_key
    ```

4.  **Run the App**
    ```bash
    flutter run
    ```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License.
