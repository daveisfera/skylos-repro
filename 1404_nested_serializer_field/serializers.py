from rest_framework import serializers


class Review(serializers.Serializer):
    text = serializers.CharField()


class Application(serializers.Serializer):
    name = serializers.CharField()

    class Meta:
        fields = ("name",)


class ApplicationDetail(Application):
    history = Review(many=True, read_only=True)

    class Meta(Application.Meta):
        fields = (*Application.Meta.fields, "history")


def never_called():
    return 0
