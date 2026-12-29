class Importer:
    def process(self):
        return self.rows()


class Csv(Importer):
    def rows(self):
        return ["csv"]


class Xls(Importer):
    def rows(self):
        return ["xls"]

    def never_called(self):
        return 0


class Upload:
    def __init__(self, kind):
        self.kind = kind

    def importer_class(self):
        if self.kind == "csv":
            return Csv
        return Xls

    def run(self):
        return self.importer_class()().process()


print(Upload("csv").run(), Upload("xls").run())
