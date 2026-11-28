import com.riwaa.app.AdhanFetch;
import com.sun.net.httpserver.HttpServer;
import java.io.*;
import java.net.InetSocketAddress;
import java.nio.file.Files;
import java.util.Arrays;
import java.util.Random;

/** اختبار منطق تنزيل المؤذن (AdhanFetch) على الحاسوب بخادم HTTP محلي. */
public class AdhanFetchTest {
  static int fails = 0, hits = 0;
  static void check(String n, boolean ok) { System.out.println((ok ? "  ✔ " : "  ✘ ") + n); if (!ok) fails++; }
  static String result(String url, File d, boolean allowHttp) {
    try { return AdhanFetch.fetch(url, d, 3000, 3000, allowHttp); } catch (Exception e) { return "ERR:" + e.getMessage(); }
  }
  static void audioHeaders(com.sun.net.httpserver.HttpExchange ex) { ex.getResponseHeaders().add("Content-Type", "audio/mpeg"); }

  public static void main(String[] args) throws Exception {
    HttpServer s = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
    final byte[] audio = new byte[200000]; new Random(1).nextBytes(audio);
    s.createContext("/ok.mp3", ex -> { hits++; audioHeaders(ex); ex.sendResponseHeaders(200, audio.length); ex.getResponseBody().write(audio); ex.close(); });
    s.createContext("/404.mp3", ex -> { ex.sendResponseHeaders(404, -1); ex.close(); });
    s.createContext("/page.mp3", ex -> { byte[] b = "<html>error</html>".getBytes(); ex.getResponseHeaders().add("Content-Type", "text/html"); ex.sendResponseHeaders(200, b.length); ex.getResponseBody().write(b); ex.close(); });
    s.createContext("/tiny.mp3", ex -> { audioHeaders(ex); ex.sendResponseHeaders(200, 100); ex.getResponseBody().write(new byte[100]); ex.close(); });
    s.createContext("/huge.mp3", ex -> { audioHeaders(ex); ex.sendResponseHeaders(200, 0); try { OutputStream o = ex.getResponseBody(); byte[] c = new byte[1 << 20]; for (int i = 0; i < 17; i++) o.write(c); } catch (IOException e) {} ex.close(); });
    s.createContext("/cut.mp3", ex -> { audioHeaders(ex); ex.sendResponseHeaders(200, 100000); try { OutputStream o = ex.getResponseBody(); o.write(new byte[5000]); o.flush(); ex.close(); } catch (IOException e) {} });
    s.start();
    String base = "http://127.0.0.1:" + s.getAddress().getPort();
    File d = Files.createTempDirectory("muez").toFile();

    String r1 = result(base + "/ok.mp3", d, true);
    File f = new File(d, AdhanFetch.fname(base + "/ok.mp3"));
    check("تنزيل ناجح: downloaded والملف مطابق للأصل بايتاً ببايت", r1.equals("downloaded") && f.isFile() && Arrays.equals(Files.readAllBytes(f.toPath()), audio));
    check("الاستدعاء الثاني: ready دون طلب جديد للشبكة", result(base + "/ok.mp3", d, true).equals("ready") && hits == 1);
    check("404 → http-404 ولا يبقى ملف", result(base + "/404.mp3", d, true).equals("ERR:http-404") && d.list().length == 1);
    check("صفحة HTML بدل الصوت → not-audio", result(base + "/page.mp3", d, true).equals("ERR:not-audio") && d.list().length == 1);
    check("ملف صغير جداً → empty وبلا بقايا .part", result(base + "/tiny.mp3", d, true).equals("ERR:empty") && d.list().length == 1);
    check("ملف أكبر من 15 م.ب → too-big وبلا بقايا", result(base + "/huge.mp3", d, true).equals("ERR:too-big") && d.list().length == 1);
    String rc = result(base + "/cut.mp3", d, true);
    check("انقطاع الاتصال أثناء التنزيل → خطأ (لا ملف ناقص يُعتمد)", rc.startsWith("ERR:") && d.list().length == 1);
    check("http مرفوض في الإنتاج (https فقط) → bad-url", result(base + "/ok.mp3", d, false).equals("ERR:bad-url"));
    check("خادم غير متاح → خطأ سريع دون تعليق", result("http://127.0.0.1:1/x.mp3", d, true).startsWith("ERR:"));
    new File(d, "old.part").createNewFile(); new File(d, "other.mp3").createNewFile();
    AdhanFetch.cleanup(d, f.getName());
    check("cleanup يُبقي ملف المؤذن الحالي فقط", d.list().length == 1 && f.exists());
    s.stop(0);
    System.out.println(fails == 0 ? "كل اختبارات التنزيل نجحت" : fails + " اختبار فشل");
    System.exit(fails == 0 ? 0 : 1);
  }
}
