def load(items):
    def attempt(item):
        return Loader(item).run()

    from loader import Loader, warm_up

    warm_up()
    return [attempt(item) for item in items]


def never_called():
    return 0


print(load([1, 2]))
