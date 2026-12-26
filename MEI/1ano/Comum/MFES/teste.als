module Email_spec
  use set.Fset
  type user 
  type content
  type message = { from : user;
                   to_ : user; 
                   content : content }
 
  type stateT = abstract { mutable sent : fset message ;
                           mutable inbox : fset (user, message) }      
    invariant { forall u :user, m :message. mem (u,m) inbox -> m.to_ = u }
    by { sent = empty ; inbox = empty }
 
 
  val send (f t :user) (c :content) (state :stateT) : ()
    writes  { state.sent }
    ensures { let m = { from = f ; to_ = t ; content = c }
              in state.sent = add m (old state.sent) }
    ensures { state.inbox = old state.inbox }
 
 
  val receive (t :user) (m :message) (state :stateT) : ()
    writes   { state.sent, state.inbox }
    requires { m.to_ = t }
    ensures  { state.sent = remove m (old state.sent) }
    ensures  { state.inbox = add (t,m) (old state.inbox) }
 
end