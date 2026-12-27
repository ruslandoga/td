#include <erl_nif.h>
#include <stdatomic.h>
#include <string.h>
#include <td/telegram/td_json_client.h>

static int get_request(ErlNifEnv* env, ERL_NIF_TERM json,
                       ErlNifBinary* request) {
  if (!enif_is_binary(env, json) && !enif_is_list(env, json)) return 0;

  // TDLib requires a null-terminated string. Append the terminator while
  // flattening the iodata and reject any earlier null that would truncate it.
  ERL_NIF_TERM list = enif_make_list2(env, json, enif_make_int(env, 0));
  if (!enif_inspect_iolist_as_binary(env, list, request)) return 0;
  return memchr(request->data, 0, request->size - 1) == NULL;
}

static ERL_NIF_TERM make_response(ErlNifEnv* env, const char* response) {
  if (!response) return enif_make_atom(env, "nil");

  // TDLib reuses this buffer on the next call from the same thread.
  size_t size = strlen(response);
  ERL_NIF_TERM term;
  unsigned char* data = enif_make_new_binary(env, size, &term);
  if (!data)
    return enif_raise_exception(env, enif_make_atom(env, "out_of_memory"));
  memcpy(data, response, size);
  return term;
}

static ERL_NIF_TERM create_client_id(ErlNifEnv* env, int argc,
                                     const ERL_NIF_TERM argv[]) {
  return enif_make_int(env, td_create_client_id());
}

static ERL_NIF_TERM send_request(ErlNifEnv* env, int argc,
                                 const ERL_NIF_TERM argv[]) {
  int client_id;
  ErlNifBinary request;
  if (!enif_get_int(env, argv[0], &client_id) ||
      !get_request(env, argv[1], &request)) {
    return enif_make_badarg(env);
  }

  td_send(client_id, (const char*)request.data);
  return enif_make_atom(env, "ok");
}

static ERL_NIF_TERM execute(ErlNifEnv* env, int argc,
                            const ERL_NIF_TERM argv[]) {
  ErlNifBinary request;
  if (!get_request(env, argv[0], &request)) return enif_make_badarg(env);

  return make_response(env, td_execute((const char*)request.data));
}

static ERL_NIF_TERM receive(ErlNifEnv* env, int argc,
                            const ERL_NIF_TERM argv[]) {
  double timeout;
  if (!enif_get_double(env, argv[0], &timeout)) return enif_make_badarg(env);

  // TDLib aborts the VM if two threads enter td_receive at once.
  static atomic_flag receiving = ATOMIC_FLAG_INIT;
  if (atomic_flag_test_and_set(&receiving)) {
    return enif_raise_exception(env, enif_make_atom(env, "already_receiving"));
  }

  ERL_NIF_TERM result = make_response(env, td_receive(timeout));
  atomic_flag_clear(&receiving);
  return result;
}

static ErlNifFunc nif_funcs[] = {
    {"create_client_id", 0, create_client_id, 0},
    {"send", 2, send_request, 0},
    {"execute", 1, execute, 0},
    {"recv", 1, receive, ERL_NIF_DIRTY_JOB_IO_BOUND},
};

ERL_NIF_INIT(Elixir.TD, nif_funcs, NULL, NULL, NULL, NULL)
