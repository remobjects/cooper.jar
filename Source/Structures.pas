namespace RemObjects.Elements.System;

interface

type
  VarParameter<T> = public sealed class
  private
  public
    constructor; empty;
    constructor(aVal: T);
    Value: T; // KEEP as variable
  end;

  // Retain source parameter names and tagged constant defaults for dynamic
  // library calls; debug local-variable tables are not a runtime contract.
  [java.lang.annotation.Retention(value := java.lang.annotation.RetentionPolicy.RUNTIME)]
  DynamicArguments = public interface(java.lang.annotation.Annotation)
    method names: array of String;
    method defaults: array of String;
  end;

  ObsoleteMarker = public interface(java.lang.annotation.Annotation)
    method message: String;
    method fatal: Boolean;
  end;

  OutParameter = public interface(java.lang.annotation.Annotation)
  end;

  ValueTypeParameter = public interface(java.lang.annotation.Annotation)
  end;

  // Erased array copies must distinguish record wrappers from references.
  [java.lang.annotation.Retention(value := java.lang.annotation.RetentionPolicy.RUNTIME)]
  RecordType = public interface(java.lang.annotation.Annotation)
  end;

  ReadOnlyMethod = public interface(java.lang.annotation.Annotation)
  end;

implementation

constructor VarParameter<T>(aVal: T);
begin
  Value := aVal;
end;

end.