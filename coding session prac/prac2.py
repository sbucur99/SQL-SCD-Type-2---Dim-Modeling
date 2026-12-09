
"""
Challenge 2 — Encapsulate a Bank Account
Beginner
Concepts: Encapsulation, private attributes, properties, access control.

Task: Build a bank account that cannot be modified directly through its public interface.

Requirements:

Reject negative or zero transactions.
Reject withdrawals exceeding the balance.
Provide a read-only balance property.
class BankAccount:

# TODO: Read-only balance property

"""

class BankAccount:
    def __init__(self, initial_balance):
        self.__balance = initial_balance

    def deposit(self, amount):
        if amount <= 0:
            raise ValueError("Deposit amount must be positive.")
        self.__balance += amount

    def withdraw(self, amount):
        if amount <= 0:
            raise ValueError("Withdrawal amount must be positive.")
        if amount > self.__balance:
            raise ValueError("Insufficient funds.")
        self.__balance -= amount

    @property
    def balance(self):
        return self.__balance



account = BankAccount(1000)
account.deposit(500)
account.withdraw(200)

assert account.balance == 1300

try:
    account.withdraw(2000)
    raise AssertionError("Expected ValueError")
except ValueError:
    pass

print("Challenge passed!")