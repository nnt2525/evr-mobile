package com.cpeup.evr

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    // savedInstanceState ไม่ว่าง แปลว่า Android ปิดแอปไปเพื่อคืนหน่วยความจำ แล้วเปิดกลับมาใหม่
    // ต้องทิ้ง intent เดิม ไม่งั้นแจ้งเตือนที่เคยแตะไปแล้วจะพาไปหน้านั้นซ้ำ
    override fun onCreate(savedInstanceState: Bundle?) {
        if (savedInstanceState != null) intent = Intent()
        super.onCreate(savedInstanceState)
    }
}
