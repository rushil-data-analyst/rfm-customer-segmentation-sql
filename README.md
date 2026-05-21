# rfm-customer-segmentation-sql
RFM Customer Segmentation analysis on 500K+ real e-commerce transactions using SQL

# 🛒 RFM Customer Segmentation — SQL

## 📌 Project Overview
Performed RFM (Recency, Frequency, Monetary) analysis on 
500,000+ real e-commerce transactions to segment 4,338 
customers into actionable business categories.

## 🎯 Business Questions Answered
- Who are our most valuable customers?
- Which customers are at risk of churning?
- How much revenue does each segment generate?
- Where should marketing budget be focused?

## 🛠️ Tools Used
- SQL (SQLite)
- sqliteonline.com
- Dataset: E-Commerce Data (Kaggle - 541,909 transactions)

## 📊 Key Findings
- Only 126 Champions (2.9%) generate 38% of total revenue
- Classic 80/20 rule confirmed in real data
- 1,035 At Risk customers need immediate re-engagement
- Champion customers average 32.8 orders and £26,293 spend
- Potential Loyalists (1,143) are the biggest growth opportunity

## 🧹 Data Cleaning Performed
- Removed 135,080 rows with null CustomerID
- Removed 10,624 negative quantity rows (returns)
- Removed 2,517 zero price rows
- Removed 9,288 cancellation transactions
- Final clean dataset: ~384,000 rows

## 💡 SQL Concepts Used
- 4-layer CTE pipeline
- Data cleaning & NULL handling
- RFM scoring with CASE WHEN
- Window functions for percentage calculation
- CAST for data type conversion
- Real 500K+ row dataset
