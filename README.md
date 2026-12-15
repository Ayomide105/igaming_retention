# Player Retention and Cohorts

> Do new players come back, and when should CRM contact them?

![Retention table](docs/retention_cohorts.png)

## 1. The problem
CRM (the team that contacts customers) needs to know how quickly new sign-ups stop betting.

## 2. The data
Synthetic (made-up) data: 5,000 players who signed up October 2025 to September 2026.
Source: https://github.com/Ayomide105/igaming_dataset

## 3. The approach
1. Grouped players by the month they signed up.
2. Checked who placed a bet in each later month.
3. Worked out the share still betting after 1, 2 and 3 months.

## 4. The findings
Out of every 10 people who sign up, about 3 bet the next month, and only 1 or 2 bet in the third month.

## 5. The recommendation
Contact new sign-ups within their first month, and test it against a group that is not contacted.

## 6. Limitations
- The data is synthetic, so it says nothing about a real company.
- Percentages include people who never placed a bet.
- It is monthly, so it cannot show which day players leave.

## 7. Technical appendix
SQL Server, using CTEs (named temporary results). Code: [sql/01_retention.sql](sql/01_retention.sql)