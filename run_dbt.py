import sys
from dbt.cli.main import dbtRunner

result = dbtRunner().invoke(sys.argv[1:])
sys.exit(0 if result.success else 1)