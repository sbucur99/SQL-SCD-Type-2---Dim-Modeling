"""
Challenge 1 — Build an Employee Class
Beginner
Concepts: 
    Classes, 
    objects, 
    constructors, 
    instance variables, 
    class variables, 
    instance methods, 
    static methods.

Task: Implement an Employee class that tracks employee information and calculates salaries.

Requirements:



"""

class Employee:
    # class var
    company = "DataCorp"

    def __init__(self, name, salary):
        self.name = name
        self.salary = salary
        

    # inc salary
    def give_raise(self, percent):
        self.salary = self.salary * (1 + percent / 100)

    # returns bonus (10% of salary)    
    def annual_bonus(self):
        return .1 * self.salary

    # static method  (meaning global? or using @)
    # returns True for nonnegative salaries.
    @staticmethod
    def is_valid_salary(salary):
        return salary >= 0


# Create two employee objects and demonstrate that they have independent salaries.

emp1 = Employee("Alice", 80000)
emp2 = Employee("Bob", 100000)

emp1.give_raise(10)

assert emp1.salary == 88000
assert emp2.salary == 100000
assert emp1.annual_bonus() == 8800
assert Employee.is_valid_salary(-100) is False
assert Employee.is_valid_salary(50000) is True

print("Challenge passed!")



