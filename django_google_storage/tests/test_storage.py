from django.core.files.base import ContentFile
from django.core.files.storage import storages
from django.test import SimpleTestCase


class Tests(SimpleTestCase):
    maxDiff = None

    def test_save(self):
        file_name = storages["default"].save(
            "test_folder/test.txt", ContentFile(b"hello world")
        )
        self.assertEqual(file_name, "test_folder/test.txt")

    def test_open(self):
        storages["default"].save(
            "test_folder/test.txt", ContentFile(b"hello world")
        )
        with storages["default"].open(
                "test_folder/test.txt"
        ) as file:
            content = file.read()
            self.assertEqual(content, b"hello world")

    def test_url(self):
        storages["default"].save(
            "test_folder/test.txt", ContentFile(b"hello world")
        )
        url = storages["default"].url("test_folder/test.txt")
        self.assertIn(
            "test_folder/test.txt",
            url,
        )
        self.assertIn(
            "X-Goog-Signature=",
            url,
        )
