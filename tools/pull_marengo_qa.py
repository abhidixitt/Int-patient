import subprocess
from pathlib import Path
adb=r'C:\Users\admin\AppData\Local\Android\Sdk\platform-tools\adb.exe'
for key in ['sumant-gupta','anurag-aggarwal','sushma-sharma','ritesh-mongha','sameer-kumar','manu-shankar','gajinder-goyal','tarun-sharma']:
 subprocess.run([adb,'pull',f'/sdcard/Android/data/com.example.int_pateint/files/qa-{key}.pdf',f'output/marengo/qa-{key}.pdf'],check=True)
