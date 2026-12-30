// Positive dynamic invocation/indexing/default/keyword guards and negative
// null-primitive/invalid-keyword guards exercise the runtime reflection binder.
// Check erased array copies for independent records and shared object slots.
namespace Cooper.DynamicHelpersFixture;

uses
  RemObjects.Elements.System;

type
  Sample = record
  public
    Value: Integer;
  end;

  Program = public class
  public
    class method ExpectRejected(target: Object; args: array of Object; names: array of String);
    begin
      var rejected := false;
      try DynamicHelpers.Invoke(target, 'Pair', 2, args, names);
      except on DynamicInvokeException do rejected := true; end;
      if not rejected then raise new Exception('Invalid argument binding was accepted');
    end;

    class method Main(aArgs: array of String): Int32;
    begin
      var lSamples := new Sample[2];
      lSamples[0].Value := 8;
      var lRaw := lSamples.clone;
      ArrayUtils.copyRecordSlots(array of Object(lRaw));
      var lCopy := array of Sample(lRaw);
      lCopy[0].Value := 11;
      if (lSamples[0].Value <> 8) or (lCopy[0].Value <> 11) then
        raise new Exception('Erased array copy aliased record slots');
      var lTarget := new DynamicInvokeTarget;
      var lObjects: array of Object := [lTarget, nil];
      if ArrayUtils.copyRecordSlots(lObjects)[0] <> lTarget then
        raise new Exception('Object reference was copied as a record');
      var lObjectResult := DynamicHelpers.Invoke(lTarget, 'AcceptObject', 0, [new Object]);
      if String(lObjectResult) ≠ 'object' then
        raise new Exception('Object argument did not resolve through DynamicHelpers');

      if String(DynamicHelpers.Invoke(lTarget, 'AcceptObject', 0, [nil])) <> 'missing' then
        raise new Exception('Null reference argument did not bind');
      var lRejected := false;
      try
        DynamicHelpers.Invoke(lTarget, 'AcceptInteger', 0, [nil]);
      except
        on e: DynamicInvokeException do lRejected := true;
      end;
      if not lRejected then
        raise new Exception('Null primitive argument was accepted');

      var lNumberResult := DynamicHelpers.Invoke(lTarget, 'AcceptInteger', 0, [Int16(42)]);
      if String(lNumberResult) ≠ 'integer:42' then
        raise new Exception('Integral argument was not coerced through DynamicHelpers');

      var lArray: array of Object := ['first', 'second'];
      if String(DynamicHelpers.GetMember(lArray, nil, 0, [1])) <> 'second' then
        raise new Exception('Dynamic array indexing lost the target instance');

      var lMap := new java.util.HashMap<String, Object>;
      lMap.put('sun', 'three');
      var lDynamic: dynamic := lMap;
      if String(lDynamic['sun']) <> 'three' then
        raise new Exception('Dynamic map indexing did not read the key');
      DynamicHelpers.SetMember(lMap, nil, 0, ['sun', 'direct']);
      if String(lMap.get('sun')) <> 'direct' then
        raise new Exception('Runtime map setter did not write the key');
      lDynamic['sun'] := 'four';
      if String(lMap.get('sun')) <> 'four' then
        raise new Exception('Dynamic map indexing did not write the key');

      if String(DynamicHelpers.Invoke(lTarget, 'Optional', 2, [String('A')], [''])) <> 'A/DEFAULT' then
        raise new Exception('Optional default was not supplied');
      if String(DynamicHelpers.Invoke(lTarget, 'Pair', 2, [String('B'), String('A')], ['second', 'first'])) <> 'A/B' then
        raise new Exception('Keyword values were treated as positional');
      if String(DynamicHelpers.Invoke(lTarget, 'Pair', 2, [String('A'), String('B')])) <> 'A/B' then
        raise new Exception('Legacy positional ABI changed');
      ExpectRejected(lTarget, [String('A'), String('B')], ['first', 'unknown']);
      ExpectRejected(lTarget, [String('A'), String('B')], ['', 'first']);
      ExpectRejected(lTarget, [String('B')], ['second']);

      result := 0;
    end;
  end;

  DynamicInvokeTarget = public class
  public
    method Pair(first, second: String): String;
    begin exit first + '/' + second; end;
    method Optional(first: String; second: String := 'DEFAULT'): String;
    begin exit first + '/' + second; end;

    method AcceptObject(aValue: Object): String;
    begin
      if aValue = nil then
        exit 'missing';
      result := 'object';
    end;

    method AcceptInteger(aValue: Int32): String;
    begin
      result := 'integer:' + aValue.toString;
    end;
  end;

end.
