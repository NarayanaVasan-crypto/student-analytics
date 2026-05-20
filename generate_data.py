# python/generate_data.py
# Generates realistic student data for the analytics project
# Author: Narayana Vasan S S

import pandas as pd
import numpy as np
import random
from faker import Faker

fake = Faker('en_IN')
random.seed(42)
np.random.seed(42)

# ── Config ─────────────────────────────────────────────────────────
NUM_STUDENTS = 100
SUBJECTS = [
    ('CS301', 'Data Structures', 4, 5),
    ('CS302', 'Database Systems', 4, 5),
    ('CS303', 'Operating Systems', 3, 5),
    ('CS304', 'Computer Networks', 3, 6),
    ('CS305', 'Machine Learning', 4, 6),
]
DEPARTMENTS = ['CSE', 'ECE', 'MECH', 'CIVIL']

# ── Generate Students ───────────────────────────────────────────────
students = []
for i in range(1, NUM_STUDENTS + 1):
    dept = random.choice(DEPARTMENTS)
    year = random.randint(1, 4)
    students.append({
        'student_id':  i,
        'name':        fake.name(),
        'roll_number': f"{dept[:2]}{random.randint(20,22)}{str(i).zfill(3)}",
        'department':  dept,
        'year':        year,
        'email':       fake.email()
    })

df_students = pd.DataFrame(students)

# ── Generate Marks ──────────────────────────────────────────────────
marks = []
mark_id = 1
for sid in range(1, NUM_STUDENTS + 1):
    for j, (code, name, credits, sem) in enumerate(SUBJECTS, 1):
        # Realistic distribution: most students pass, some fail
        performance = np.random.normal(loc=0.65, scale=0.2)
        performance = np.clip(performance, 0.1, 1.0)

        internal   = round(performance * 30, 2)   # max 30
        external   = round(performance * 70, 2)   # max 70
        attendance = round(np.random.uniform(60, 100), 1)

        marks.append({
            'mark_id':    mark_id,
            'student_id': sid,
            'subject_id': j,
            'internal':   internal,
            'external':   external,
            'total':      round(internal + external, 2),
            'attendance': attendance,
            'exam_year':  2024
        })
        mark_id += 1

df_marks = pd.DataFrame(marks)

# ── Export to Excel ─────────────────────────────────────────────────
with pd.ExcelWriter('student_analytics.xlsx', engine='openpyxl') as writer:
    df_students.to_excel(writer, sheet_name='Students', index=False)
    df_marks.to_excel(writer, sheet_name='Marks', index=False)

    # Summary sheet
    summary = df_marks.merge(df_students[['student_id','name','department']], on='student_id')
    pivot = summary.groupby('department')['total'].agg(['mean','count','min','max']).round(2)
    pivot.columns = ['Avg Score', 'Total Records', 'Min Score', 'Max Score']
    pivot.to_excel(writer, sheet_name='Department Summary')

print("✅ Generated student_analytics.xlsx with", NUM_STUDENTS, "students and", len(marks), "mark records")

# ── SQL INSERT statements ────────────────────────────────────────────
with open('seed_data_generated.sql', 'w') as f:
    f.write("USE student_db;\n\n-- Students\n")
    for _, row in df_students.iterrows():
        f.write(f"INSERT INTO students (student_id, name, roll_number, department, year, email) VALUES "
                f"({row.student_id}, '{row['name'].replace(chr(39), '')}', '{row.roll_number}', "
                f"'{row.department}', {row.year}, '{row.email}');\n")

    f.write("\n-- Marks\n")
    for _, row in df_marks.iterrows():
        f.write(f"INSERT INTO marks (student_id, subject_id, internal, external, attendance, exam_year) VALUES "
                f"({row.student_id}, {row.subject_id}, {row.internal}, {row.external}, {row.attendance}, {row.exam_year});\n")

print("✅ Generated seed_data_generated.sql")
