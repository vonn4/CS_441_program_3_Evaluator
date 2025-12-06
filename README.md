# Program 3 — Expression Evaluator with Environment  
**CS 441 — Functional Programming**  
**Author:** Victor Olatunji  
**Language:** Racket  
**Submission:** Program 3 (Fall 2025)

---

## 📌 Overview

This project extends a simple numeric evaluator into a fully functional mini-interpreter with variable bindings, assignments, removals, identifier lookups, arithmetic expressions, and structured error handling. The interpreter uses a functional (immutable) environment and a custom `Result` type to handle both successful evaluations and failures while threading state throughout execution.

The program supports the following expression types:

- `(num n)`
- `(add e1 e2)`
- `(sub e1 e2)`
- `(mult e1 e2)`
- `(div e1 e2)`
- `(id a)`
- `(define a)`
- `(define a expr)`
- `(assign a expr)`
- `(remove a)`

Each evaluation returns a Result value:

- `(success (list value env))`
- `(failure (list message env))`

Failures **never** modify the environment, and expressions propagate failures upward.

---

## 📁 File Structure

program3/
│
├── result.rkt # Defines Result type, predicates, extractors
├── environment.rkt # Functional environment: lookup, extend, update, remove
├── evaluator.rkt # Core interpreter: numeric operations + id/define/assign/remove
├── repl.rkt # Read–Eval–Print Loop with quote unwrapping
├── main.rkt # Launches the REPL with an empty environment
│
├── llm-prompts.txt # Required per course rubric
├── llm-code.txt # Required per course rubric
└── citations.txt # Required per course rubric

yaml
Copy code

---

## 🚀 Running the Interpreter

1. Open **main.rkt** in DrRacket.
2. Press **Run**.
3. Enter expressions at the prompt using quoted forms. Example:

'(add (num 3) (num 4))
Success: 7
State: ()

perl
Copy code

You can use `quit` to exit the REPL:

quit
Goodbye!

yaml
Copy code

---

## 🧪 Test Suite (Recommended for Verification)

These inputs verify correct behavior, error handling, and environment management.

### **Basic arithmetic**
'(num 10)
'(add (num 3) (num 4))

markdown
Copy code

### **Definition and assignment**
'(define x)
'(assign x (num 5))
'(id x)
'(add (id x) (num 3))

markdown
Copy code

### **Removal**
'(remove x)
'(id x)

markdown
Copy code

### **Redefinition errors**
'(define a)
'(define a) ; should fail: already defined

markdown
Copy code

### **Double assignment errors**
'(assign a (num 10))
'(assign a (num 20)) ; should fail: already assigned

markdown
Copy code

### **Undefined identifiers**
'(id y)

markdown
Copy code

### **Removing nonexistent identifiers**
'(remove wow)

markdown
Copy code

### **Nested expression failure**
'(add (num 3) (div (num 10) (num 0)))

markdown
Copy code

### **Failed definition (due to failing expression)**
'(define k (div (num 20) (num 0)))

yaml
Copy code

---

## 🧠 Features Implemented

- Complete arithmetic expression handling
- Fully functional immutable environment
- Identifier lookup with error output
- Definition of uninitialized and initialized variables
- Assignment restricted to undefined variables only
- Removal of variables with correct error handling
- State threading across nested expressions
- REPL with quoting fix for user-friendly input

---

## 🛠 Known Constraints

- All input expressions must be provided in quoted form (e.g., `'(num 5)`).
- The interpreter does not support multi-argument arithmetic or user-defined functions.
- Environments grow with new bindings but do not rebalance (simple association list).

---

## 🤖 LLM Usage Statement

This project uses ChatGPT (GPT-5.1) as a tool for:

- Structuring the project
- Generating initial scaffolding
- Debugging tricky edge cases
- Drafting documentation and test suites
- Providing guidance on environment immutability and Result threading

All AI-generated code is included in `llm-code.txt`, and all prompts are included in `llm-prompts.txt`, in accordance with course policy.  
All final implementation decisions and debugging were performed by me.

---

## 📚 Citations

See `citations.txt` for a full list of sources, including:

- ChatGPT (GPT-5.1)
- Racket documentation
- Course starter files

---
