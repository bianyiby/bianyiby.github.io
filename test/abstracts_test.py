from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

from scripts import fetch_abstracts as abstracts


class AbstractTests(unittest.TestCase):
    def test_missing_math_is_never_published_as_plain_text(self):
        for text in ("Saber ()", "10<sup>3</sup>", "Speedup <inline-formula>x</inline-formula>.",
                     "Result &lt;mml:math&gt;x&lt;/mml:math&gt;"):
            self.assertIsNone(abstracts.clean_abstract(text))
        self.assertEqual(abstracts.clean_abstract("A &amp; B  <i>text</i>"), "A & B text")

    @patch.object(abstracts.time, "sleep")
    @patch.object(abstracts, "fetch_abstract", return_value="New abstract")
    def test_only_fill_missing_fields_once(self, fetch, _sleep):
        with TemporaryDirectory() as directory:
            path = Path(directory) / "papers.bib"
            original = ('@article{a, doi={10.1/a}}\n\n'
                        '@article{b, DOI="10.1/b", Abstract={Keep {NTT}}}\n'
                        '@article{c, title={No DOI}}\n')
            path.write_text(original)
            self.assertEqual(abstracts.update_bib_file(path), 1)
            self.assertEqual(abstracts.update_bib_file(path), 0)
            fetch.assert_called_once_with("10.1/a")
            self.assertEqual(path.read_text(), original.replace(
                "10.1/a}}", "10.1/a},\n  abstract    = {New abstract}\n}"))
