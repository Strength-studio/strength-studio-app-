import unittest
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import verify_api_contract


class VerifyApiContractTests(unittest.TestCase):
    def test_live_mobile_repo_matches_openapi_snapshot(self):
        res = verify_api_contract.verify()
        self.assertEqual(res["status"], "OK")
        self.assertGreater(res["openapiPathCount"], 50)
        self.assertGreater(res["verifiedMobilePaths"], 10)


if __name__ == "__main__":
    unittest.main()
