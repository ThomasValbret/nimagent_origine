proc doSomething*[T](val: T): T {.inline, raises: [].} =
  return val
