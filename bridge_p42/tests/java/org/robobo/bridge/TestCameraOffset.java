package org.robobo.bridge;
public class TestCameraOffset {
 public static void main(String[] args) {
  int[] a=Hooks.cameraOffset();
  if(a[0]!=12000||a[1]!=-8000)throw new AssertionError("Private OptiFine origin not read");
  if(12002.5f-a[0]!=2.5f||-7997.5f-a[1]!=2.5f)throw new AssertionError("Wrong rebase sign");
  System.out.println("PASS: private OptiFine camera offsets and signs");
 }
}
