// SPDX-License-Identifier: Apache-2.0
// Copyright Pionix GmbH and Contributors to EVerest
#include "MiniEVSE.hpp"

namespace module {

void MiniEVSE::init() {
    invoke_init(*p_main);
}

void MiniEVSE::ready() {
    invoke_ready(*p_main);
}

} // namespace module
