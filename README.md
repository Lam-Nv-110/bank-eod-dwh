# bank-eod-dwh

T+1 end-of-day (EOD) data warehouse for a **simulated** retail bank, built on Google Cloud with Terraform, Kestra, BigQuery and dbt.

> **Disclaimer:** all data in this project is **simulated / synthetic**, generated with Python and Faker for a fictional bank ("VBank"). No real customer, account or bank data is used, and the project has not been deployed at any real bank.

**Status:** work in progress.

## 1. Problem

Every night, VBank's core banking system exports end-of-day files (customers, accounts, transactions, closing balances) plus a control file. This project loads them into BigQuery, validates them against the control file, deduplicates, masks personal data, and reconciles computed balances against the core system so that trusted reports are ready on the morning of D+1.

_More detail to come._

## 2. Architecture

_To be added._

## 3. Dashboard

_To be added._

## 4. Design decisions

_To be added: EOD file interface, idempotent loads, lookback window, PII masking, partitioning and clustering._

## 5. Planted data errors and how the pipeline handles them

_To be added._

## 6. Results

_To be added: bytes scanned with/without partitioning, number of tests, reconciliation rate._

## 7. How to run

_To be added._

## 8. Limitations and future work

_To be added._

## Ideas for later

_None yet. New ideas are parked here instead of being built before the core pipeline works._