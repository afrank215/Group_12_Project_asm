2. Hiding and Recovering Secrets in/From a Program Binary
Recommended group size: 2–4

Please install and go through the basics of a reverse-engineering tool (such as Ghidra) 

https://github.com/NationalSecurityAgency/ghidra/releasesLinks to an external site.

Your application must be written in assembly language and should require a password (secret) for full execution.

You will produce several variations of the application, progressively increasing the difficulty of recovering the secret. For example:

The secret is stored as ASCII characters.

The secret is stored using a simple encryption method.

Only a hash of the secret (e.g., MD5) is present in the binary.

You may also obfuscate your code to make it harder for an attacker to understand your program’s logic. 
One or two teammates will act as adversaries. They will not have direct access to your source (assembly) code and will only be given the binary. Their goal is to recover the original secret or make the program run fully.

Different teams will also attempt to reverse engineer and break each other’s binary programs.
