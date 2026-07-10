# 🏢 Smart Real Estate Ecosystem: Price Prediction & Recommendation

An end-to-end real estate solution featuring a cross-platform mobile application and a custom data-driven machine learning backend. This project demonstrates full-stack capability, from automated data scraping to mobile UI deployment.

## 🚀 Key Features

### 1. Mobile Application (Flutter)
* **Price Prediction Engine:** Allows users to input property specifications to receive real-time, ML-backed price estimates.
* **Smart Recommendation System:** Suggests properties based on user preferences and historical market data.
* **Cross-Platform Architecture:** Developed with Flutter for seamless performance on both Android and iOS devices.

### 2. Data Engineering & Machine Learning (Python)
* **Custom Web Scraper:** Automated data extraction pipelines to gather diverse and up-to-date real estate listings.
* **Data Preprocessing:** Cleaning and structuring raw data (CSV) for model training.
* **Predictive Modeling:** Deep learning models trained and optimized using TensorFlow (`.tflite` integration for mobile edge computing).

## 🛠️ Technology Stack
* **Frontend:** Flutter, Dart
* **Data Mining:** Python (BeautifulSoup/Selenium)
* **Machine Learning:** TensorFlow, Scikit-learn, Pandas, NumPy
* **Deployment:** TensorFlow Lite (Edge AI)

## 📁 Project Structure
The repository is organized into a monorepo architecture:
* `/mobile-app` - Contains the complete Flutter source code, UI components, and TFLite model integrations.
* `/veri-cekme` - Houses the Python scripts for web scraping, Jupyter Notebooks for data analysis, and model training pipelines.
