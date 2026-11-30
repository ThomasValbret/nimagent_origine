type
  User* = object
    name: string
    age: int
  
  Config = ref object
    path: string
