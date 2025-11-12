# Finstream Project

This repository contains a **learning project** built with Ruby on Rails, focused on modeling simple financial transactions such as **deposit**, **withdrawal**, and **transfer**.

## Purpose
The main goal of this project was to **practice working with concurrency and large datasets**.  
It is not intended for production use, but rather as a demonstration of technical skills and practical exercises.

## Features
- Basic models for financial transactions (deposit, withdrawal, transfer).
- Rake tasks for:
  - Generating a large volume of test data.
  - Partitioning an existing table to improve scalability.
- Scripts and examples are available in the [`lib/tasks`](lib/tasks) directory.

## Learning Focus
This project helped me strengthen my expertise in:
- **PostgreSQL**: partitioning, handling large datasets.
- **Concurrency**: experimenting with multi-threaded data generation.
- **Ruby on Rails**: building models, rake tasks, and clean code structure.
- **Redis**: added as a practical extension, used to implement a write limiter based on a sorted set.  
  Two middleware scripts demonstrate this implementation.

## Notes
- This is a **student project**, created for educational purposes.  
- It is designed to make it easier for companies to evaluate my knowledge and practice without diving deeply into the project itself.
