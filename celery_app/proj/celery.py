from celery import Celery

app = Celery("proj", task_routes=("proj.router.route_task",))
