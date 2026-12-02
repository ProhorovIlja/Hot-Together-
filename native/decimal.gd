extends RefCounted
# Exact unsigned decimal arithmetic; no float conversion of balances.
static func valid(s: Variant) -> bool:
	if not s is String or s.is_empty() or s.length()>4096:
		return false
	for i in range(s.length()):
		if s.unicode_at(i)<48 or s.unicode_at(i)>57:
			return false
	return true

static func norm(s: String) -> String:
	var i:=0
	while i<s.length()-1 and s[i]=="0":
		i+=1
	return s.substr(i)

static func compare(a: String,b: String) -> int:
	a=norm(a)
	b=norm(b)
	if a.length()!=b.length():
		return -1 if a.length()<b.length() else 1
	return 0 if a==b else (-1 if a<b else 1)

static func add(a: String,b: String) -> String:
	var result:=""
	var carry:=0
	for k in range(maxi(a.length(),b.length())):
		var x:=a.unicode_at(a.length()-1-k)-48 if k<a.length() else 0
		var y:=b.unicode_at(b.length()-1-k)-48 if k<b.length() else 0
		var sum:=x+y+carry
		result=str(sum%10)+result
		@warning_ignore("integer_division")
		carry=sum/10
	if carry>0:
		result=str(carry)+result
	return norm(result)

static func mul_small(a: String,b: int) -> String:
	# b is a bounded daily rate, not a balance.
	assert(b>=0 and b<=1000000000)
	var result:=""
	var carry:int=0
	for k in range(a.length()-1,-1,-1):
		var value:int=(a.unicode_at(k)-48)*b+carry
		result=str(value%10)+result
		@warning_ignore("integer_division")
		carry=value/10
	return norm((str(carry) if carry>0 else "")+result)

static func div_small(a: String,b: int) -> Array:
	assert(b>0 and b<=1000000000)
	var result:=""
	var rem:int=0
	for k in range(a.length()):
		var value:int=rem*10+a.unicode_at(k)-48
		@warning_ignore("integer_division")
		var q:int=value/b
		result+=str(q)
		rem=value%b
	return [norm(result),rem]

static func projection(a: String) -> int:
	return 9007199254740991 if compare(a,"9007199254740991")>0 else a.to_int()

static func subtract(a: String,b: String) -> String:
	assert(compare(a,b)>=0)
	var result:=""
	var borrow:=0
	for k in range(a.length()):
		var x:=a.unicode_at(a.length()-1-k)-48-borrow
		var y:=b.unicode_at(b.length()-1-k)-48 if k<b.length() else 0
		borrow=0
		if x<y:
			x+=10
			borrow=1
		result=str(x-y)+result
	return norm(result)
