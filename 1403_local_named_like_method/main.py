class Base:
    pass


class Client(Base):
    def dates(self):
        return [1]

    def never_called(self):
        return 0


def run(client):
    dates = client.dates()
    return dates


print(run(Client()))
