import javax.tools.*; import com.sun.source.util.JavacTask; import java.util.*; import java.io.*;
public class ParseJava { public static void main(String[] a) throws Exception {
  JavaCompiler c = ToolProvider.getSystemJavaCompiler(); DiagnosticCollector<JavaFileObject> d = new DiagnosticCollector<>();
  StandardJavaFileManager fm = c.getStandardFileManager(d, null, null); List<File> fs = new ArrayList<>(); for (String s : a) fs.add(new File(s));
  JavacTask t = (JavacTask) c.getTask(null, fm, d, null, null, fm.getJavaFileObjectsFromFiles(fs)); t.parse();
  int err = 0; for (Diagnostic<? extends JavaFileObject> x : d.getDiagnostics()) { if (x.getKind()==Diagnostic.Kind.ERROR) err++; System.out.println(x.getKind()+" "+new File(x.getSource().getName()).getName()+":"+x.getLineNumber()+" "+x.getMessage(null)); }
  System.out.println("fichiers analysés: "+fs.size()+" | erreurs de syntaxe: "+err); System.exit(err==0?0:1); } }
