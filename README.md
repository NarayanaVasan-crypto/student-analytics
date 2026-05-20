# student-analytics
MySQL → Excel → Power BI analytics dashboard
# 📊 Student Performance & Attendance Analytics Dashboard

End-to-end analytics project: MySQL → Excel → Power BI.

## ✨ Features
- Normalised MySQL relational database (students, subjects, marks)
- 4 analytical SQL queries (JOIN, GROUP BY, HAVING, CASE WHEN)
- Excel workbook with PivotTables, VLOOKUP, conditional formatting, Slicers
- Power BI dashboard with 4 DAX measures + 5 interactive visuals
- Power Query automation — reduced reporting time from 6hr → 30min

## 🛠️ Tech Stack
`MySQL` `Excel` `Power BI` `DAX` `Power Query` `Python (Pandas)`

## 📁 Project Structure
```
student-analytics/
├── sql/
│   ├── schema.sql          ← Database schema
│   ├── seed_data.sql       ← Sample data
│   └── analytical_queries.sql
├── excel/
│   └── student_dashboard.xlsx
├── powerbi/
│   └── student_dashboard.pbix
├── python/
│   └── generate_data.py    ← Pandas data generator
└── README.md
```

## ⚙️ Setup

### MySQL
```bash
mysql -u root -p < sql/schema.sql
mysql -u root -p student_db < sql/seed_data.sql
mysql -u root -p student_db < sql/analytical_queries.sql
```

### Python Data Generator
```bash
pip install pandas faker openpyxl
python python/generate_data.py
```

## 👤 Author
**Narayana Vasan S S**
