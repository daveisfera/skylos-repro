class _Replayer:
    def __init__(self):
        self.seen = []

    def replay(self, events):
        for event in events:
            self._handle(event)
        return self.seen

    def _handle(self, event):
        self.seen.append(event)

    def never_called(self):
        return 0


def replay_events(events):
    return _Replayer().replay(events)


print(replay_events(["a"]))
