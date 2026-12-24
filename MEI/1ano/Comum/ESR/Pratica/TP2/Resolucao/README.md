## Compilar e correr à mão

Sempre a partir de `src/`:

```bash
cd src
javac -d out Main.java Bootstrapper/*.java Topologia/*.java Video/*.java
java -cp out Main --regenerar --extra n18,n21,n23,n24   # gera Topologias/overlay.conf (20 nós)
```

Em cada nó do CORE (num terminal do nó, dentro de `src/`):

```bash
java -cp out Bootstrapper.No 10.0.0.20 --bootstrap --stream f1 --stream f2   # n1: bootstrapper e servidor
java -cp out Bootstrapper.No 10.0.0.20                                       # nó intermédio
java -cp out Bootstrapper.No 10.0.0.20 --stream f3 --stream f4               # n12: segundo servidor
java -cp out Bootstrapper.No 10.0.0.20 --quero 10.0.0.20/f1 --quero 10.0.11.20/f3   # cliente
```
