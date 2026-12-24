from rest_framework.response import Response
from rest_framework.views import APIView

from serializers import ApplicationDetail


class DetailView(APIView):
    def get(self, request):
        return Response(ApplicationDetail({"name": "a", "history": [{"text": "b"}]}).data)
