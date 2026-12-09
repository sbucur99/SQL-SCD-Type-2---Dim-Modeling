"""
Challenge 3 — Build Polymorphic Data Readers
Intermediate
Concepts: Inheritance, method overriding, polymorphism.

Task: Create two readers that implement a shared read() method.

Requirements:

Implement process(reader) to uppercase every record.
Do not use isinstance() or conditional checks to identify the reader type.

"""

class DataReader:
    def read(self):
        pass

class CSVReader(DataReader):
    def read(self):
        return ["csv1", "csv2"]

class APIReader(DataReader):
    def read(self):
        return ["api1", "api2"]

def process(reader):
    records = reader.read()
    
    upper_records = []
    for r in records:
        upper_records.append(r.upper())

    # list comprehension version (shorthand for the loop)
    # return [r.upper() for r in records]
    
    return upper_records

assert process(CSVReader()) == ["CSV1", "CSV2"]
assert process(APIReader()) == ["API1", "API2"]

print("Challenge passed!")