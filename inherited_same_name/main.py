class PlayerData:
    def _load(self):
        return ["player"]


class TeamData:
    def _load(self):
        return ["team"]

    def never_called(self):
        return 0


class PlayerReport(PlayerData):
    def build(self):
        return self._load()


class TeamReport(TeamData):
    def build(self):
        return self._load()


print(PlayerReport().build(), TeamReport().build())
