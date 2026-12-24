def route_task(name, args, kwargs, options, task=None, **kw):
    return {"queue": "special"}


def never_called():
    return 0
