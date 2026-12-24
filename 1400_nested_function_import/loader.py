class Loader:
    def __init__(self, item):
        self.item = item

    def run(self):
        return self.item


def warm_up():
    print("ready")
